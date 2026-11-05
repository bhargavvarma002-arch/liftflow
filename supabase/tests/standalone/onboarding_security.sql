\set ON_ERROR_STOP on
-- Plain PostgreSQL companion to the pgTAP suite; transaction rolls back data.
begin;
insert into auth.users(id, email) values
  ('00000000-0000-0000-0000-0000000000a1', 'phase3-a@example.invalid'),
  ('00000000-0000-0000-0000-0000000000b2', 'phase3-b@example.invalid');
select set_config('test.valid_profile', '{"goal":"strength","experience":"beginner","age":30,"height_cm":175,"weight_kg":75,"equipment":"full_gym","custom_equipment":[],"training_days":3,"session_minutes":45,"constraints":"","units":"metric","consent":true}', true);

set local role anon;
do $$ begin
  begin
    perform public.save_onboarding_draft('{}', 0, 0);
    raise exception 'anonymous draft save unexpectedly succeeded';
  exception when insufficient_privilege then null;
  end;
  begin
    perform 1 from public.profiles;
    raise exception 'anonymous profile read unexpectedly succeeded';
  exception when insufficient_privilege then null;
  end;
end $$;

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000a1', true);
do $$
declare
  v_payload jsonb := current_setting('test.valid_profile')::jsonb;
  v_case jsonb;
  v_revision bigint;
begin
  assert public.save_onboarding_draft('{"goal":"strength"}', 1, 0) = 1,
    'new draft must start at revision one';
  assert (select revision from public.onboarding_drafts) = 1,
    'owner must be able to read their own draft';
  begin
    insert into public.onboarding_drafts(user_id, payload)
    values ('00000000-0000-0000-0000-0000000000b2', '{}');
    raise exception 'direct draft insert unexpectedly succeeded';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.profiles(user_id)
    values ('00000000-0000-0000-0000-0000000000a1');
    raise exception 'direct profile insert unexpectedly succeeded';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.save_onboarding_draft('{}', 0, 0);
    raise exception 'duplicate initial draft unexpectedly overwrote a row';
  exception when serialization_failure then
    assert sqlerrm = 'onboarding_conflict';
  end;
  assert public.save_onboarding_draft(v_payload, 8, 1) = 2,
    'valid CAS update must advance the revision';
  begin
    perform public.save_onboarding_draft('{}', 0, 1);
    raise exception 'stale draft save unexpectedly succeeded';
  exception when serialization_failure then
    assert sqlerrm = 'onboarding_conflict';
  end;

  -- Each invalid profile must fail before any server completion is recorded.
  for v_case in select value from jsonb_array_elements(jsonb_build_array(
    '[]'::jsonb,
    v_payload - 'age',
    jsonb_set(v_payload, '{age}', '17'),
    jsonb_set(v_payload, '{age}', '"30"'),
    jsonb_set(v_payload, '{height_cm}', '250.1'),
    jsonb_set(v_payload, '{weight_kg}', '19.9'),
    jsonb_set(v_payload, '{training_days}', '7'),
    jsonb_set(v_payload, '{session_minutes}', '20'),
    jsonb_set(v_payload, '{goal}', '"not-a-goal"'),
    jsonb_set(v_payload, '{units}', '"not-a-unit"'),
    jsonb_set(v_payload, '{constraints}', to_jsonb(repeat('x', 501))),
    jsonb_set(v_payload, '{consent}', 'false')
  )) loop
    begin
      perform public.finalize_onboarding(v_case, 2, '2026-10-29');
      raise exception 'invalid profile unexpectedly completed: %', v_case;
    exception when invalid_parameter_value then
      assert sqlerrm = 'invalid_onboarding_profile';
    end;
  end loop;
  begin
    perform public.finalize_onboarding(v_payload, 2, '');
    raise exception 'empty consent version unexpectedly accepted';
  exception when invalid_parameter_value then
    assert sqlerrm = 'invalid_onboarding_profile';
  end;
  begin
    perform public.finalize_onboarding(jsonb_set(v_payload, '{equipment}', '"custom"'), 2, '2026-10-29');
    raise exception 'empty custom equipment unexpectedly accepted';
  exception when invalid_parameter_value then
    assert sqlerrm = 'invalid_custom_equipment';
  end;
  begin
    perform public.finalize_onboarding(v_payload, 1, '2026-10-29');
    raise exception 'stale finalization unexpectedly succeeded';
  exception when serialization_failure then
    assert sqlerrm = 'onboarding_conflict';
  end;
  assert (select count(*) from public.profiles) = 0,
    'invalid/stale attempts must not create a profile';
  assert (select revision from public.onboarding_drafts) = 2,
    'invalid finalization must leave the draft revision unchanged';
  v_revision := public.finalize_onboarding(v_payload, 2, '2026-10-29');
  assert v_revision = 3, 'valid finalization must advance the draft revision';
  assert (select completed_at is not null and consented_at is not null
    and consent_version = '2026-10-29' and goal = 'strength'
    and onboarding_revision = 3
    from public.profiles), 'server must persist validated completion/consent';
  assert (select revision = 3 and current_step = 8 from public.onboarding_drafts),
    'profile and completed draft must commit atomically';
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000b2', true);
do $$ begin
  assert (select count(*) from public.profiles) = 0, 'B cannot read A profile';
  assert (select count(*) from public.onboarding_drafts) = 0, 'B cannot read A draft';
  assert public.save_onboarding_draft('{"goal":"endurance"}', 1, 0) = 1,
    'B must receive a separate draft';
  begin
    update public.profiles set user_id = '00000000-0000-0000-0000-0000000000b2';
    raise exception 'client profile ownership reassignment unexpectedly succeeded';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.onboarding_drafts set user_id = '00000000-0000-0000-0000-0000000000a1';
    raise exception 'client draft ownership reassignment unexpectedly succeeded';
  exception when insufficient_privilege then null;
  end;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000a1', true);
do $$ begin
  assert (select revision from public.onboarding_drafts) = 3,
    'B cannot mutate A draft';
  begin
    perform public.finalize_onboarding(current_setting('test.valid_profile')::jsonb, 2, '2026-10-29');
    raise exception 'replayed completion unexpectedly succeeded';
  exception when serialization_failure then
    assert sqlerrm = 'onboarding_conflict';
  end;
end $$;

do $$ begin
  assert public.save_onboarding_draft('{"goal":"endurance"}', 1, 3) = 4,
    'a new partial edit must advance only the draft';
  assert (select p.onboarding_revision <> d.revision
    from public.profiles p join public.onboarding_drafts d using (user_id)),
    'old profile completion must not match a newer partial draft revision';
end $$;

select set_config('request.jwt.claim.sub', '', true);
do $$ begin
  begin
    perform public.save_onboarding_draft('{}', 0, 0);
    raise exception 'missing JWT subject unexpectedly accepted';
  exception when invalid_authorization_specification then
    assert sqlerrm = 'authentication_required';
  end;
end $$;
rollback;
select 'PASS: standalone ownership, validation, CAS, atomic completion, and replay checks' as result;
