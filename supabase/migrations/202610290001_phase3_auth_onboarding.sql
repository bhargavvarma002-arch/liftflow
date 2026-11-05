-- Phase 3: authenticated, resumable onboarding. Existing workout data is untouched.
begin;

create table public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  goal text not null check (goal in ('build_muscle', 'strength', 'general_fitness', 'endurance')),
  experience text not null check (experience in ('beginner', 'intermediate', 'advanced')),
  age smallint not null check (age between 18 and 120),
  height_cm numeric not null check (height_cm between 80 and 250),
  weight_kg numeric not null check (weight_kg between 20 and 400),
  equipment text not null check (equipment in ('full_gym', 'dumbbells', 'bodyweight', 'custom')),
  custom_equipment jsonb,
  training_days smallint not null check (training_days between 2 and 6),
  session_minutes smallint not null check (session_minutes in (30, 45, 60, 75, 90)),
  constraints text not null default '' check (char_length(constraints) <= 500),
  units text not null check (units in ('metric', 'imperial')),
  consent_version text not null check (char_length(btrim(consent_version)) between 1 and 100),
  consented_at timestamptz not null,
  completed_at timestamptz not null,
  onboarding_revision bigint not null check (onboarding_revision > 0),
  updated_at timestamptz not null default now()
);

create table public.onboarding_drafts (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null check (jsonb_typeof(payload) = 'object'),
  current_step integer not null default 0 check (current_step between 0 and 8),
  revision bigint not null default 1 check (revision > 0),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.onboarding_drafts enable row level security;

create policy profiles_read_own on public.profiles
  for select to authenticated using ((select auth.uid()) = user_id);
create policy onboarding_drafts_read_own on public.onboarding_drafts
  for select to authenticated using ((select auth.uid()) = user_id);

-- All writes go through the narrowly scoped RPCs below. Even an owner cannot
-- reassign a row or forge completed_at/consented_at with a direct client write.
revoke all on public.profiles, public.onboarding_drafts from public, anon, authenticated;
grant select on public.profiles, public.onboarding_drafts to authenticated;

create function public.save_onboarding_draft(
  p_payload jsonb,
  p_step integer,
  p_expected_revision bigint
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  v_user_id uuid := auth.uid();
  v_revision bigint;
begin
  if v_user_id is null then
    raise exception using errcode = '28000', message = 'authentication_required';
  end if;
  if jsonb_typeof(p_payload) is distinct from 'object'
     or octet_length(p_payload::text) > 16384
     or p_step is null or p_step not between 0 and 8
     or p_expected_revision is null or p_expected_revision < 0 then
    raise exception using errcode = '22023', message = 'invalid_onboarding_draft';
  end if;

  if p_expected_revision = 0 then
    insert into public.onboarding_drafts(user_id, payload, current_step, revision)
    values (v_user_id, p_payload, p_step, 1)
    on conflict (user_id) do nothing
    returning revision into v_revision;
  else
    update public.onboarding_drafts
    set payload = p_payload,
        current_step = p_step,
        revision = revision + 1,
        updated_at = now()
    where user_id = v_user_id and revision = p_expected_revision
    returning revision into v_revision;
  end if;

  if v_revision is null then
    raise exception using errcode = '40001', message = 'onboarding_conflict';
  end if;
  return v_revision;
end;
$$;

create function public.finalize_onboarding(
  p_payload jsonb,
  p_expected_revision bigint,
  p_consent_version text
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  v_user_id uuid := auth.uid();
  v_revision bigint;
  v_age integer;
  v_height numeric;
  v_weight numeric;
  v_training_days integer;
  v_session_minutes integer;
  v_custom jsonb := p_payload -> 'custom_equipment';
begin
  if v_user_id is null then
    raise exception using errcode = '28000', message = 'authentication_required';
  end if;
  if jsonb_typeof(p_payload) is distinct from 'object'
     or octet_length(p_payload::text) > 16384
     or p_consent_version is null
     or char_length(btrim(p_consent_version)) not between 1 and 100
     or p_payload -> 'consent' is distinct from 'true'::jsonb then
    raise exception using errcode = '22023', message = 'invalid_onboarding_profile';
  end if;

  -- JSON types are validated before casts: strings that resemble numbers and
  -- missing fields cannot bypass the server's completion requirements.
  if jsonb_typeof(p_payload -> 'goal') is distinct from 'string'
     or p_payload ->> 'goal' not in ('build_muscle', 'strength', 'general_fitness', 'endurance')
     or jsonb_typeof(p_payload -> 'experience') is distinct from 'string'
     or p_payload ->> 'experience' not in ('beginner', 'intermediate', 'advanced')
     or jsonb_typeof(p_payload -> 'equipment') is distinct from 'string'
     or p_payload ->> 'equipment' not in ('full_gym', 'dumbbells', 'bodyweight', 'custom')
     or jsonb_typeof(p_payload -> 'units') is distinct from 'string'
     or p_payload ->> 'units' not in ('metric', 'imperial')
     or jsonb_typeof(p_payload -> 'age') is distinct from 'number'
     or (p_payload ->> 'age') !~ '^[0-9]{1,3}$'
     or jsonb_typeof(p_payload -> 'height_cm') is distinct from 'number'
     or jsonb_typeof(p_payload -> 'weight_kg') is distinct from 'number'
     or jsonb_typeof(p_payload -> 'training_days') is distinct from 'number'
     or (p_payload ->> 'training_days') !~ '^[0-9]$'
     or jsonb_typeof(p_payload -> 'session_minutes') is distinct from 'number'
     or (p_payload ->> 'session_minutes') !~ '^[0-9]{2}$'
     or jsonb_typeof(p_payload -> 'constraints') is distinct from 'string'
     or char_length(p_payload ->> 'constraints') > 500 then
    raise exception using errcode = '22023', message = 'invalid_onboarding_profile';
  end if;

  v_age := (p_payload ->> 'age')::integer;
  v_height := (p_payload ->> 'height_cm')::numeric;
  v_weight := (p_payload ->> 'weight_kg')::numeric;
  v_training_days := (p_payload ->> 'training_days')::integer;
  v_session_minutes := (p_payload ->> 'session_minutes')::integer;
  if v_age not between 18 and 120 or v_height not between 80 and 250
     or v_weight not between 20 and 400 or v_training_days not between 2 and 6
     or v_session_minutes not in (30, 45, 60, 75, 90) then
    raise exception using errcode = '22023', message = 'invalid_onboarding_profile';
  end if;

  if v_custom is not null and v_custom <> 'null'::jsonb then
    if jsonb_typeof(v_custom) is distinct from 'array' then
      raise exception using errcode = '22023', message = 'invalid_custom_equipment';
    end if;
    if jsonb_array_length(v_custom) > 30 or exists (
      select 1 from jsonb_array_elements(v_custom) as item(value)
      where jsonb_typeof(item.value) is distinct from 'string'
        or char_length(btrim(item.value #>> '{}')) not between 1 and 80
    ) then
      raise exception using errcode = '22023', message = 'invalid_custom_equipment';
    end if;
  end if;
  if p_payload ->> 'equipment' = 'custom'
     and (v_custom is null or v_custom = 'null'::jsonb
       or jsonb_array_length(v_custom) = 0) then
    raise exception using errcode = '22023', message = 'invalid_custom_equipment';
  end if;

  -- The CAS update and profile write share one transaction. A stale device
  -- cannot complete onboarding over newer remote answers, even after login.
  v_revision := public.save_onboarding_draft(p_payload, 8, p_expected_revision);
  insert into public.profiles (
    user_id, goal, experience, age, height_cm, weight_kg, equipment,
    custom_equipment, training_days, session_minutes, constraints, units,
    consent_version, consented_at, completed_at, onboarding_revision
  ) values (
    v_user_id, p_payload ->> 'goal', p_payload ->> 'experience', v_age,
    v_height, v_weight, p_payload ->> 'equipment',
    nullif(v_custom, 'null'::jsonb), v_training_days, v_session_minutes,
    p_payload ->> 'constraints', p_payload ->> 'units',
    btrim(p_consent_version), now(), now(), v_revision
  ) on conflict (user_id) do update set
    goal = excluded.goal,
    experience = excluded.experience,
    age = excluded.age,
    height_cm = excluded.height_cm,
    weight_kg = excluded.weight_kg,
    equipment = excluded.equipment,
    custom_equipment = excluded.custom_equipment,
    training_days = excluded.training_days,
    session_minutes = excluded.session_minutes,
    constraints = excluded.constraints,
    units = excluded.units,
    consent_version = excluded.consent_version,
    consented_at = excluded.consented_at,
    completed_at = excluded.completed_at,
    onboarding_revision = excluded.onboarding_revision,
    updated_at = now();
  return v_revision;
end;
$$;

revoke all on function public.save_onboarding_draft(jsonb, integer, bigint) from public, anon;
revoke all on function public.finalize_onboarding(jsonb, bigint, text) from public, anon;
grant execute on function public.save_onboarding_draft(jsonb, integer, bigint) to authenticated;
grant execute on function public.finalize_onboarding(jsonb, bigint, text) to authenticated;

commit;
