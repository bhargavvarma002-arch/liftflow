-- Service-only rate limit for live subscription verification.
begin;
create table public.entitlement_verification_limits (
  user_id uuid primary key references auth.users(id) on delete cascade,
  window_started_at timestamptz not null default now(),
  requests integer not null check(requests between 1 and 60)
);
alter table public.entitlement_verification_limits enable row level security;
revoke all on public.entitlement_verification_limits from public, anon, authenticated;
grant all on public.entitlement_verification_limits to service_role;
create function public.reserve_entitlement_verification(p_user_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_requests integer;
begin
  if p_user_id is null then return false; end if;
  insert into public.entitlement_verification_limits(user_id,window_started_at,requests)
  values(p_user_id,now(),1)
  on conflict(user_id) do update set
    window_started_at = case when public.entitlement_verification_limits.window_started_at <= now()-interval '1 hour' then now() else public.entitlement_verification_limits.window_started_at end,
    requests = case when public.entitlement_verification_limits.window_started_at <= now()-interval '1 hour' then 1 else public.entitlement_verification_limits.requests+1 end
  where public.entitlement_verification_limits.window_started_at <= now()-interval '1 hour' or public.entitlement_verification_limits.requests < 60
  returning requests into v_requests;
  return v_requests is not null;
end;
$$;
revoke all on function public.reserve_entitlement_verification(uuid) from public, anon, authenticated;
grant execute on function public.reserve_entitlement_verification(uuid) to service_role;
commit;
