-- Additive cloud data layer. Never run this migration against an unreviewed project.
begin;

create table public.sync_records (
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check(kind in ('workout','plan','program','settings','body','custom_exercise')),
  id uuid not null,
  payload jsonb not null check(jsonb_typeof(payload) = 'object'),
  deleted boolean not null default false,
  revision bigint not null check(revision > 0),
  cursor bigint generated always as identity,
  updated_at timestamptz not null default now(),
  primary key(user_id,kind,id)
);
create index sync_records_owner_cursor on public.sync_records(user_id,cursor);
create table public.sync_operations (
  user_id uuid not null references auth.users(id) on delete cascade,
  operation_id uuid not null,
  request_hash text not null,
  revision bigint not null,
  cursor bigint not null,
  created_at timestamptz not null default now(),
  primary key(user_id,operation_id)
);
create table public.entitlements (
  user_id uuid primary key references auth.users(id) on delete cascade,
  is_active boolean not null default false,
  expires_at timestamptz,
  source text not null check(source = 'revenuecat'),
  verified_at timestamptz not null,
  updated_at timestamptz not null default now()
);
create table public.billing_events (
  event_id text primary key check(length(event_id) between 1 and 200),
  user_id uuid references auth.users(id) on delete cascade,
  observed_at timestamptz not null,
  created_at timestamptz not null default now()
);
create table public.ai_usage (
  user_id uuid not null references auth.users(id) on delete cascade,
  day date not null,
  requests integer not null default 0,
  primary key(user_id,day)
);

alter table public.sync_records enable row level security;
alter table public.sync_operations enable row level security;
alter table public.entitlements enable row level security;
alter table public.billing_events enable row level security;
alter table public.ai_usage enable row level security;
create policy sync_read_own on public.sync_records for select to authenticated using(user_id = (select auth.uid()));
create policy entitlement_read_own on public.entitlements for select to authenticated using(user_id = (select auth.uid()));
revoke all on public.sync_records,public.sync_operations,public.entitlements,public.billing_events,public.ai_usage from public,anon,authenticated;
grant select on public.sync_records,public.entitlements to authenticated;
-- service_role is provided by Supabase. Standalone tests create only its role stub.
grant all on public.sync_records,public.sync_operations,public.entitlements,public.billing_events,public.ai_usage to service_role;

create function public.validate_sync_payload(p_kind text,p_payload jsonb,p_deleted boolean)
returns void language plpgsql set search_path = '' as $$
declare v_item jsonb; v_ex jsonb; v_date timestamptz; v_sets jsonb; v_exercises jsonb;
begin
  if p_kind not in ('workout','plan','program','settings','body','custom_exercise')
    or p_kind is null or p_deleted is null or jsonb_typeof(p_payload) is distinct from 'object'
    or octet_length(p_payload::text) > 524288
    or p_payload ?| array['user_id','owner_id','is_premium','entitlement','service_role'] then
    raise exception using errcode='22023',message='invalid_sync_payload';
  end if;
  if p_deleted then return; end if;
  if p_kind in ('workout','plan') then
    if jsonb_typeof(p_payload->'name') is distinct from 'string'
      or length(btrim(p_payload->>'name')) not between 1 and 200
      or jsonb_typeof(p_payload->'exercises') is distinct from 'array' then
      raise exception using errcode='22023',message='invalid_workout_snapshot';
    end if;
    v_exercises := p_payload->'exercises';
    if jsonb_array_length(v_exercises) > 100 then
      raise exception using errcode='22023',message='invalid_workout_snapshot';
    end if;
    for v_ex in select value from jsonb_array_elements(v_exercises) loop
      if (v_ex->>'id') is null or (v_ex->>'id') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
        or (v_ex->>'exercise_id') is null or (v_ex->>'exercise_id') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
        or jsonb_typeof(v_ex->'name') is distinct from 'string' or length(btrim(v_ex->>'name')) not between 1 and 200
        or coalesce(v_ex->>'target_sets','') !~ '^[0-9]{1,2}$'
        or (v_ex->>'target_sets')::integer not between 0 and 50
        or coalesce(v_ex->>'target_reps','') !~ '^[0-9]{1,3}$'
        or (v_ex->>'target_reps')::integer not between 0 and 999
        or jsonb_typeof(v_ex->'target_weight_kg') is distinct from 'number'
        or (v_ex->>'target_weight_kg')::numeric not between 0 and 2000
        or coalesce(v_ex->>'position','') !~ '^[0-9]{1,3}$'
        or coalesce(v_ex->>'rest_seconds','') !~ '^[0-9]{1,5}$'
        or (v_ex->>'rest_seconds')::integer > 7200 then
        raise exception using errcode='22023',message='invalid_exercise_snapshot';
      end if;
    end loop;
    if (select count(*) <> count(distinct value->>'id') from jsonb_array_elements(v_exercises)) then
      raise exception using errcode='22023',message='duplicate_session_exercise';
    end if;
  end if;
  if p_kind = 'workout' then
    if coalesce(p_payload->>'status','') not in ('active','completed','abandoned')
      or jsonb_typeof(p_payload->'sets') is distinct from 'array'
      or jsonb_typeof(p_payload->'started_at') is distinct from 'string' then
      raise exception using errcode='22023',message='invalid_workout_snapshot';
    end if;
    v_date := (p_payload->>'started_at')::timestamptz;
    v_sets := p_payload->'sets';
    if jsonb_array_length(v_sets) > 2000 then
      raise exception using errcode='22023',message='invalid_workout_snapshot';
    end if;
    for v_item in select value from jsonb_array_elements(v_sets) loop
      if coalesce(v_item->>'id','') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
        or coalesce(v_item->>'set_type','') not in ('warmUp','working','drop','failure','assisted')
        or coalesce(v_item->>'reps','') !~ '^[0-9]{1,4}$'
        or (v_item->>'reps')::integer > 9999
        or jsonb_typeof(v_item->'weight_kg') is distinct from 'number'
        or (v_item->>'weight_kg')::numeric not between 0 and 2000
        or coalesce(v_item->>'set_number','') !~ '^[0-9]{1,3}$'
        or (v_item->>'set_number')::integer not between 1 and 100
        or not exists(select 1 from jsonb_array_elements(v_exercises) e where e->>'id'=v_item->>'session_exercise_id' and e->>'exercise_id'=v_item->>'exercise_id')
        or (v_item->>'rpe' is not null and (v_item->>'rpe')::numeric not between 1 and 10)
        or (v_item->>'rir' is not null and (v_item->>'rir')::numeric not between 0 and 10)
        or (v_item->>'duration_seconds' is not null and (v_item->>'duration_seconds')::numeric not between 0 and 86400)
        or (v_item->>'distance_meters' is not null and (v_item->>'distance_meters')::numeric not between 0 and 1000000)
        or length(coalesce(v_item->>'notes','')) > 2000 then
        raise exception using errcode='22023',message='invalid_logged_set';
      end if;
      v_date := (v_item->>'completed_at')::timestamptz;
      if v_date is null then raise exception using errcode='22023',message='invalid_logged_set'; end if;
    end loop;
    if (select count(*) <> count(distinct value->>'id') from jsonb_array_elements(v_sets)) then
      raise exception using errcode='22023',message='duplicate_logged_set';
    end if;
  end if;
end;
$$;
revoke all on function public.validate_sync_payload(text,jsonb,boolean) from public,anon,authenticated;

create function public.apply_sync_operation(p_operation_id uuid,p_kind text,p_entity_id uuid,
 p_expected_revision bigint,p_payload jsonb,p_deleted boolean default false)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_user uuid:=auth.uid(); v_existing public.sync_records; v_op public.sync_operations;
 v_hash text; v_revision bigint; v_cursor bigint;
begin
  if v_user is null then raise exception using errcode='28000',message='authentication_required'; end if;
  if p_operation_id is null or p_entity_id is null or p_expected_revision is null or p_expected_revision<0 then
    raise exception using errcode='22023',message='invalid_sync_operation';
  end if;
  perform public.validate_sync_payload(p_kind,p_payload,p_deleted);
  -- A per-owner transaction lock orders commits as well as cursor allocation.
  -- Sequence allocation alone would allow a late commit to fall behind a pull cursor.
  perform pg_advisory_xact_lock(hashtextextended(v_user::text,0));
  v_hash:=encode(sha256(convert_to(jsonb_build_array(p_kind,p_entity_id,p_expected_revision,p_payload,p_deleted)::text,'UTF8')),'hex');
  select * into v_op from public.sync_operations where user_id=v_user and operation_id=p_operation_id;
  if found then
    if v_op.request_hash<>v_hash then raise exception using errcode='22023',message='operation_id_reused'; end if;
    return jsonb_build_object('revision',v_op.revision,'cursor',v_op.cursor);
  end if;
  select * into v_existing from public.sync_records where user_id=v_user and kind=p_kind and id=p_entity_id;
  if coalesce(v_existing.revision,0)<>p_expected_revision then
    raise exception using errcode='40001',message='sync_conflict';
  end if;
  if p_kind='plan' and v_existing.revision is not null and not p_deleted and v_existing.payload<>p_payload then
    raise exception using errcode='40001',message='immutable_plan_version';
  end if;
  if p_kind='workout' and v_existing.payload->>'status' in ('completed','abandoned')
    and not p_deleted and p_payload->>'status'='active' then
    raise exception using errcode='40001',message='completed_workout_cannot_reopen';
  end if;
  insert into public.sync_records(user_id,kind,id,payload,deleted,revision)
  values(v_user,p_kind,p_entity_id,p_payload,p_deleted,p_expected_revision+1)
  on conflict(user_id,kind,id) do update set payload=excluded.payload,deleted=excluded.deleted,
    revision=excluded.revision,cursor=default,updated_at=now()
  returning revision,cursor into v_revision,v_cursor;
  insert into public.sync_operations(user_id,operation_id,request_hash,revision,cursor)
    values(v_user,p_operation_id,v_hash,v_revision,v_cursor);
  return jsonb_build_object('revision',v_revision,'cursor',v_cursor);
end;
$$;

create function public.pull_sync_changes(p_after bigint default 0,p_limit integer default 100)
returns table(id uuid,kind text,payload jsonb,deleted boolean,revision bigint,cursor bigint)
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception using errcode='28000',message='authentication_required'; end if;
  if p_after is null or p_after<0 or p_limit is null or p_limit not between 1 and 500 then
    raise exception using errcode='22023',message='invalid_sync_cursor';
  end if;
  return query select r.id,r.kind,r.payload,r.deleted,r.revision,r.cursor from public.sync_records r
    where r.user_id=auth.uid() and r.cursor>p_after order by r.cursor limit p_limit;
end;
$$;
revoke all on function public.apply_sync_operation(uuid,text,uuid,bigint,jsonb,boolean) from public,anon;
revoke all on function public.pull_sync_changes(bigint,integer) from public,anon;
grant execute on function public.apply_sync_operation(uuid,text,uuid,bigint,jsonb,boolean),public.pull_sync_changes(bigint,integer) to authenticated;

-- Only trusted Edge Functions may persist a provider-verified entitlement.
create function public.record_verified_entitlement(p_user_id uuid,p_active boolean,p_expires_at timestamptz,
 p_verified_at timestamptz,p_event_id text default null)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if p_verified_at is null or p_verified_at>now()+interval '1 minute' or p_active is null then
    raise exception using errcode='22023',message='invalid_entitlement_verification';
  end if;
  if p_event_id is not null then
    insert into public.billing_events(event_id,user_id,observed_at) values(p_event_id,p_user_id,p_verified_at)
      on conflict(event_id) do nothing;
    if not found then return; end if;
  end if;
  insert into public.entitlements(user_id,is_active,expires_at,source,verified_at)
  values(p_user_id,p_active,p_expires_at,'revenuecat',p_verified_at)
  on conflict(user_id) do update set is_active=excluded.is_active,expires_at=excluded.expires_at,
    verified_at=excluded.verified_at,updated_at=now()
  where excluded.verified_at>=public.entitlements.verified_at;
end;
$$;
revoke all on function public.record_verified_entitlement(uuid,boolean,timestamptz,timestamptz,text) from public,anon,authenticated;
grant execute on function public.record_verified_entitlement(uuid,boolean,timestamptz,timestamptz,text) to service_role;

create function public.reserve_ai_request(p_user_id uuid,p_daily_limit integer default 20)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_requests integer;
begin
  if p_user_id is null or p_daily_limit not between 1 and 100 then return false; end if;
  if not exists(select 1 from public.entitlements where user_id=p_user_id and is_active
    and (expires_at is null or expires_at>now()) and verified_at>now()-interval '24 hours') then return false; end if;
  insert into public.ai_usage(user_id,day,requests) values(p_user_id,(now() at time zone 'UTC')::date,1)
  on conflict(user_id,day) do update set requests=public.ai_usage.requests+1
  where public.ai_usage.requests<p_daily_limit returning requests into v_requests;
  return v_requests is not null;
end;
$$;
revoke all on function public.reserve_ai_request(uuid,integer) from public,anon,authenticated;
grant execute on function public.reserve_ai_request(uuid,integer) to service_role;

-- Extend the existing profile constraints without replacing or clearing data.
alter table public.profiles drop constraint profiles_goal_check;
alter table public.profiles add constraint profiles_goal_check check(goal in ('build_muscle','strength','general_fitness','endurance','fat_loss_support'));
alter table public.profiles drop constraint profiles_equipment_check;
alter table public.profiles add constraint profiles_equipment_check check(equipment in ('full_gym','dumbbells','bodyweight','custom','barbell_rack'));

create or replace function public.finalize_onboarding(
  p_payload jsonb,
  p_expected_revision bigint,
  p_consent_version text
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  v_extra text;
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
     or p_payload ->> 'goal' not in ('build_muscle', 'strength', 'general_fitness', 'endurance', 'fat_loss_support')
     or jsonb_typeof(p_payload -> 'experience') is distinct from 'string'
     or p_payload ->> 'experience' not in ('beginner', 'intermediate', 'advanced')
     or jsonb_typeof(p_payload -> 'equipment') is distinct from 'string'
     or p_payload ->> 'equipment' not in ('full_gym', 'dumbbells', 'bodyweight', 'custom', 'barbell_rack')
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


  -- New optional answers are persisted in the revisioned onboarding draft.
  if p_payload ? 'preferred_days' then
    if jsonb_typeof(p_payload->'preferred_days') is distinct from 'array' then
      raise exception using errcode='22023', message='invalid_preferred_days';
    end if;
    if jsonb_array_length(p_payload->'preferred_days') not in (0, v_training_days)
       or exists(select 1 from jsonb_array_elements(p_payload->'preferred_days') d
                 where jsonb_typeof(d) <> 'number' or d::text !~ '^[1-7]$')
       or (select count(*) <> count(distinct d) from jsonb_array_elements(p_payload->'preferred_days') d) then
      raise exception using errcode='22023', message='invalid_preferred_days';
    end if;
  end if;
  for v_extra in select unnest(array['preferred_exercises','excluded_exercises']) loop
    if p_payload ? v_extra then
      if jsonb_typeof(p_payload->v_extra) is distinct from 'array' then
        raise exception using errcode='22023', message='invalid_exercise_preferences';
      end if;
      if jsonb_array_length(p_payload->v_extra)>120 or exists(
        select 1 from jsonb_array_elements(p_payload->v_extra) e
        where jsonb_typeof(e) <> 'string' or e #>> '{}' !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      ) or (select count(*) <> count(distinct e) from jsonb_array_elements(p_payload->v_extra) e) then
        raise exception using errcode='22023', message='invalid_exercise_preferences';
      end if;
    end if;
  end loop;
  if exists(select 1 from jsonb_array_elements_text(coalesce(p_payload->'preferred_exercises','[]'::jsonb)) p
    join jsonb_array_elements_text(coalesce(p_payload->'excluded_exercises','[]'::jsonb)) e on p=e) then
    raise exception using errcode='22023', message='conflicting_exercise_preferences';
  end if;
  if p_payload->>'start_date' is not null then
    if jsonb_typeof(p_payload->'start_date') <> 'string' or p_payload->>'start_date' !~ '^\d{4}-\d{2}-\d{2}$' then
      raise exception using errcode='22023', message='invalid_start_date';
    end if;
    begin
      if to_char((p_payload->>'start_date')::date, 'YYYY-MM-DD') <> p_payload->>'start_date' then
        raise exception using errcode='22023', message='invalid_start_date';
      end if;
    exception when datetime_field_overflow or invalid_datetime_format then
      raise exception using errcode='22023', message='invalid_start_date';
    end;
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
commit;
