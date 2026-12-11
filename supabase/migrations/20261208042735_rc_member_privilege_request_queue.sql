create table public.rc_privilege_requests (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 kind text not null check (kind in ('priority_reservation','exclusive_offer','vip_upgrade','event_surprise')),
 note text not null default '' check (char_length(note)<=500),
 status text not null default 'pending' check(status in ('pending','approved','declined','fulfilled')),
 created_at timestamptz not null default now()
);
create unique index rc_one_pending_privilege on public.rc_privilege_requests(user_id,kind) where status='pending';
alter table public.rc_privilege_requests enable row level security;
revoke all on public.rc_privilege_requests from public,anon,authenticated;
grant select on public.rc_privilege_requests to authenticated;
grant insert(kind,note) on public.rc_privilege_requests to authenticated;
grant select,insert,update on public.rc_privilege_requests to service_role;
create policy rc_privilege_read_own on public.rc_privilege_requests for select to authenticated using ((select auth.uid())=user_id);
create policy rc_privilege_request_own on public.rc_privilege_requests for insert to authenticated with check ((select auth.uid())=user_id and status='pending' and exists(select 1 from public.royal_club_members m where m.user_id=(select auth.uid())));
