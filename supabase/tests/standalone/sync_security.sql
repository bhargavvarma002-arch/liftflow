-- Run only against a disposable database with both migrations applied.
\set ON_ERROR_STOP on
begin;
insert into auth.users(id,email) values
 ('11111111-1111-4111-8111-111111111111','a@example.test'),
 ('22222222-2222-4222-8222-222222222222','b@example.test');
set local role authenticated;
select set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',true);
do $$
declare first_result jsonb; repeated jsonb;
begin
  first_result := public.apply_sync_operation('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','settings',
    'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',0,'{"units":"metric"}'::jsonb,false);
  repeated := public.apply_sync_operation('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','settings',
    'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',0,'{"units":"metric"}'::jsonb,false);
  if first_result <> repeated or (first_result->>'revision')::int <> 1 then
    raise exception 'idempotent retry returned an unexpected result';
  end if;
  begin
    perform public.apply_sync_operation('cccccccc-cccc-4ccc-8ccc-cccccccccccc','settings',
      'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',0,'{"units":"imperial"}'::jsonb,false);
    raise exception 'stale revision accepted';
  exception when serialization_failure then null; end;
  begin
    update public.sync_records set payload='{}'::jsonb;
    raise exception 'direct mutation permitted';
  exception when insufficient_privilege then null; end;
  begin
    perform public.reserve_entitlement_verification('11111111-1111-4111-8111-111111111111');
    raise exception 'client can call service-only rate limiter';
  exception when insufficient_privilege then null; end;
  begin
    perform public.record_verified_entitlement('11111111-1111-4111-8111-111111111111',true,now()+interval '1 day',now(),'forged');
    raise exception 'client can grant its own entitlement';
  exception when insufficient_privilege then null; end;
  begin
    perform public.apply_sync_operation('dddddddd-dddd-4ddd-8ddd-dddddddddddd','settings',
      'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee',0,'{"is_premium":true}'::jsonb,false);
    raise exception 'client entitlement accepted';
  exception when invalid_parameter_value then null; end;
end $$;
select set_config('request.jwt.claim.sub','22222222-2222-4222-8222-222222222222',true);
do $$
declare profile jsonb := '{"goal":"fat_loss_support","experience":"beginner","age":30,"height_cm":175,"weight_kg":75,"equipment":"barbell_rack","custom_equipment":[],"training_days":3,"preferred_days":[1,3,5],"start_date":"2026-11-01","preferred_exercises":[],"excluded_exercises":[],"session_minutes":45,"constraints":"","units":"metric","consent":true}'::jsonb;
begin
  if exists(select 1 from public.sync_records) then raise exception 'cross-account read'; end if;
  if exists(select 1 from public.pull_sync_changes(0,100)) then raise exception 'cross-account pull'; end if;
  if public.finalize_onboarding(profile,0,'test-version') <> 1 then
    raise exception 'new onboarding options could not be saved';
  end if;
  begin
    perform public.finalize_onboarding(jsonb_set(profile,'{preferred_days}','[1,1,5]'::jsonb),1,'test-version');
    raise exception 'duplicate preferred days accepted';
  exception when invalid_parameter_value then null; end;
end $$;
reset role;
set local role service_role;
do $$
begin
  for attempt in 1..60 loop
    if not public.reserve_entitlement_verification('11111111-1111-4111-8111-111111111111') then
      raise exception 'rate limit rejected an allowed request';
    end if;
  end loop;
  if public.reserve_entitlement_verification('11111111-1111-4111-8111-111111111111') then
    raise exception 'rate limit accepted request 61';
  end if;
  perform public.record_verified_entitlement('11111111-1111-4111-8111-111111111111',true,now()+interval '1 day',now()-interval '1 minute','event-old');
  perform public.record_verified_entitlement('11111111-1111-4111-8111-111111111111',false,now()+interval '1 day',now(),'event-new');
  perform public.record_verified_entitlement('11111111-1111-4111-8111-111111111111',true,now()+interval '1 day',now(),'event-new');
  perform public.record_verified_entitlement('11111111-1111-4111-8111-111111111111',true,now()+interval '1 day',now()-interval '2 minutes','event-stale');
  if (select is_active from public.entitlements where user_id='11111111-1111-4111-8111-111111111111') then
    raise exception 'replayed or stale event incorrectly restored entitlement';
  end if;
end $$;
rollback;
