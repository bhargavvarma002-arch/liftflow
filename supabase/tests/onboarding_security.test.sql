-- Run against a disposable Supabase database after the Phase 3 migration.
-- All fixture users and writes are rolled back. Never run in production.
begin;
create extension if not exists pgtap with schema extensions;
select extensions.plan(32);

insert into auth.users(id, email) values
  ('00000000-0000-0000-0000-0000000000a1', 'phase3-a@example.invalid'),
  ('00000000-0000-0000-0000-0000000000b2', 'phase3-b@example.invalid');
select set_config('test.valid_profile', '{"goal":"strength","experience":"beginner","age":30,"height_cm":175,"weight_kg":75,"equipment":"full_gym","custom_equipment":[],"training_days":3,"session_minutes":45,"constraints":"","units":"metric","consent":true}', true);

set local role anon;
select extensions.throws_ok(
  $$select public.save_onboarding_draft('{}', 0, 0)$$,
  '42501', 'permission denied for function save_onboarding_draft',
  'anonymous callers cannot save drafts'
);

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000a1', true);
select extensions.is(public.save_onboarding_draft('{"goal":"strength"}', 1, 0), 1::bigint,
  'the owner creates a draft at revision one');
select extensions.is((select revision from public.onboarding_drafts), 1::bigint,
  'the owner can read their own draft');
select extensions.throws_ok(
  $$insert into public.onboarding_drafts(user_id, payload) values ('00000000-0000-0000-0000-0000000000b2', '{}')$$,
  '42501', 'permission denied for table onboarding_drafts',
  'direct writes cannot forge a different draft owner'
);
select extensions.throws_ok(
  $$insert into public.profiles(user_id) values ('00000000-0000-0000-0000-0000000000a1')$$,
  '42501', 'permission denied for table profiles',
  'clients cannot forge profile completion with a direct insert'
);
select extensions.throws_ok(
  $$select public.save_onboarding_draft('{}', 0, 0)$$,
  '40001', 'onboarding_conflict', 'duplicate create cannot overwrite an existing draft'
);
select extensions.is(public.save_onboarding_draft(current_setting('test.valid_profile')::jsonb, 8, 1), 2::bigint,
  'saving the expected revision advances it exactly once');
select extensions.throws_ok(
  $$select public.save_onboarding_draft('{}', 0, 1)$$,
  '40001', 'onboarding_conflict', 'a stale device cannot overwrite a newer draft'
);
select extensions.throws_ok(
  $$select public.finalize_onboarding('[]', 2, '2026-10-29')$$,
  '22023', 'invalid_onboarding_profile', 'a non-object cannot complete onboarding'
);
select extensions.throws_ok(
  $$select public.finalize_onboarding(current_setting('test.valid_profile')::jsonb - 'age', 2, '2026-10-29')$$,
  '22023', 'invalid_onboarding_profile', 'required values are validated on the server'
);
select extensions.throws_ok(
  $$select public.finalize_onboarding(jsonb_set(current_setting('test.valid_profile')::jsonb, '{age}', '17'), 2, '2026-10-29')$$,
  '22023', 'invalid_onboarding_profile', 'minors cannot finalize an adult profile'
);
select extensions.throws_ok(
  $$select public.finalize_onboarding(jsonb_set(current_setting('test.valid_profile')::jsonb, '{equipment}', '"custom"'), 2, '2026-10-29')$$,
  '22023', 'invalid_custom_equipment', 'custom equipment must name an available item'
);
select extensions.throws_ok(
  $$select public.finalize_onboarding(current_setting('test.valid_profile')::jsonb, 2, '')$$,
  '22023', 'invalid_onboarding_profile', 'consent requires a nonempty policy version'
);
select extensions.throws_ok(
  $$select public.finalize_onboarding(jsonb_set(current_setting('test.valid_profile')::jsonb, '{consent}', 'false'), 2, '2026-10-29')$$,
  '22023', 'invalid_onboarding_profile', 'consent cannot be forged by missing validation'
);
select extensions.throws_ok(
  $$select public.finalize_onboarding(jsonb_set(current_setting('test.valid_profile')::jsonb, '{height_cm}', '250.1'), 2, '2026-10-29')$$,
  '22023', 'invalid_onboarding_profile', 'height is constrained after unit normalization'
);
select extensions.throws_ok(
  $$select public.finalize_onboarding(current_setting('test.valid_profile')::jsonb, 1, '2026-10-29')$$,
  '40001', 'onboarding_conflict', 'finalization cannot bypass the draft revision check'
);
select extensions.is((select count(*) from public.profiles), 0::bigint,
  'invalid and stale finalization did not leave a completed profile');
select extensions.is(public.finalize_onboarding(current_setting('test.valid_profile')::jsonb, 2, '2026-10-29'), 3::bigint,
  'valid finalization atomically advances the draft');
select extensions.ok((select completed_at is not null and consented_at is not null from public.profiles),
  'completion and consent timestamps come from the server');
select extensions.is((select consent_version from public.profiles), '2026-10-29',
  'the consent version is recorded on the profile');
select extensions.is((select revision from public.onboarding_drafts), 3::bigint,
  'the completed draft and profile are committed together');
select extensions.is((select onboarding_revision from public.profiles), 3::bigint,
  'profile completion is bound to the exact finalized draft revision');

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000b2', true);
select extensions.is((select count(*) from public.profiles), 0::bigint,
  'user B cannot read user A profile');
select extensions.is((select count(*) from public.onboarding_drafts), 0::bigint,
  'user B cannot read user A draft');
select extensions.is(public.save_onboarding_draft('{"goal":"endurance"}', 1, 0), 1::bigint,
  'a second account receives a separate draft');
select extensions.throws_ok(
  $$update public.profiles set user_id = '00000000-0000-0000-0000-0000000000b2'$$,
  '42501', 'permission denied for table profiles', 'ownership cannot be reassigned by a client'
);

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000a1', true);
select extensions.is((select revision from public.onboarding_drafts), 3::bigint,
  'writes from user B did not change user A draft');
select extensions.throws_ok(
  $$select public.finalize_onboarding(current_setting('test.valid_profile')::jsonb, 2, '2026-10-29')$$,
  '40001', 'onboarding_conflict', 'a replayed finalization is rejected'
);
select extensions.is(public.save_onboarding_draft('{"goal":"endurance"}', 1, 3), 4::bigint,
  'new partial answers advance the draft without finalizing it');
select extensions.ok((select p.onboarding_revision <> d.revision
  from public.profiles p join public.onboarding_drafts d using (user_id)),
  'an earlier completion cannot authorize a newer partial draft');

set local role anon;
select extensions.throws_ok($$select * from public.profiles$$,
  '42501', 'permission denied for table profiles', 'anonymous access to profiles is denied');

set local role authenticated;
select set_config('request.jwt.claim.sub', '', true);
select extensions.throws_ok($$select public.save_onboarding_draft('{}', 0, 0)$$,
  '28000', 'authentication_required', 'an authenticated role without a subject cannot act as a user');

select * from extensions.finish();
rollback;
