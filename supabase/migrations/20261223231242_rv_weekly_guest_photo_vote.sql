
create table rc.rv_weekly_photos (
  id uuid primary key default gen_random_uuid(),
  week_start date not null check (extract(dow from week_start)=6),
  owner_user_id uuid not null references public.royal_club_members(user_id),
  display_label text not null check (length(btrim(display_label)) between 1 and 60),
  object_path text not null check (object_path ~ '^rv-weekly/[A-Za-z0-9_./-]+\.(jpg|jpeg|png|webp)$' and object_path not like '%..%'),
  consent_confirmed_at timestamptz not null,
  published boolean not null default false,
  created_at timestamptz not null default now(),
  unique (week_start,owner_user_id),
  unique (week_start,id)
);
create table rc.rv_weekly_votes (
  week_start date not null,
  voter_user_id uuid not null references public.royal_club_members(user_id),
  photo_id uuid not null,
  voted_at timestamptz not null default now(),
  primary key (week_start,voter_user_id),
  foreign key (week_start,photo_id) references rc.rv_weekly_photos(week_start,id)
);
create index rv_weekly_votes_photo_idx on rc.rv_weekly_votes(week_start,photo_id);
create table rc.rv_weekly_results (
  week_start date primary key,
  photo_id uuid,
  votes bigint not null check (votes >= 0),
  bonus_tickets bigint not null check (bonus_tickets in (0,5000)),
  settled_at timestamptz not null default now(),
  foreign key(week_start,photo_id) references rc.rv_weekly_photos(week_start,id),
  check ((photo_id is null and votes=0 and bonus_tickets=0) or (photo_id is not null and votes>0 and bonus_tickets=5000))
);
alter table rc.rv_weekly_photos enable row level security;
alter table rc.rv_weekly_votes enable row level security;
alter table rc.rv_weekly_results enable row level security;
revoke all on rc.rv_weekly_photos,rc.rv_weekly_votes,rc.rv_weekly_results from public,anon,authenticated;

create function rc.rv_week_start(p_at timestamptz) returns date
language sql stable set search_path = '' as $$
 select ((p_at at time zone 'Asia/Tehran')::date -
   ((extract(dow from p_at at time zone 'Asia/Tehran')::int + 1) % 7));
$$;
revoke all on function rc.rv_week_start(timestamptz) from public,anon,authenticated;

create function public.rv_weekly_photo_status() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  w date := rc.rv_week_start(now());
  uid uuid := auth.uid();
  is_member boolean;
begin
  is_member := uid is not null
    and exists(select 1 from public.royal_club_members m join auth.users u on u.id=m.user_id
      where m.user_id=uid and u.phone_confirmed_at is not null);
  return jsonb_build_object(
    'week_start', w,
    'ends_at', (w+7)::timestamp at time zone 'Asia/Tehran',
    'eligible', is_member,
    'my_vote', (select v.photo_id from rc.rv_weekly_votes v where v.week_start=w and v.voter_user_id=uid),
    'wallet_tickets', case when is_member then coalesce((select tickets from rc.wallets where user_id=uid),0) else null end,
    'my_awards', case when is_member then coalesce((select sum(r.bonus_tickets) from rc.rv_weekly_results r join rc.rv_weekly_photos p on p.id=r.photo_id where p.owner_user_id=uid),0) else null end,
    'photos', coalesce((
      select jsonb_agg(jsonb_build_object('id',p.id,'label',p.display_label,'path',p.object_path,
        'votes',(select count(*) from rc.rv_weekly_votes v where v.week_start=w and v.photo_id=p.id))
        order by p.created_at,p.id)
      from rc.rv_weekly_photos p where p.week_start=w and p.published
      and exists(select 1 from storage.objects o where o.bucket_id='royal-one-media' and o.name=p.object_path)
    ),'[]'::jsonb),
    'previous_winner', (
      select jsonb_build_object('label',p.display_label,'path',p.object_path,'votes',r.votes,
        'week_start',r.week_start,'bonus_tickets',r.bonus_tickets)
      from rc.rv_weekly_results r join rc.rv_weekly_photos p on p.id=r.photo_id
      where r.week_start=w-7 and p.published
        and exists(select 1 from storage.objects o where o.bucket_id='royal-one-media' and o.name=p.object_path)
    )
  );
end $$;
revoke all on function public.rv_weekly_photo_status() from public,anon,authenticated;
grant execute on function public.rv_weekly_photo_status() to anon,authenticated;

create function public.rv_weekly_photo_vote(p_photo_id uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare uid uuid:=auth.uid(); w date:=rc.rv_week_start(clock_timestamp());
begin
  if uid is null or not exists(select 1 from public.royal_club_members m join auth.users u on u.id=m.user_id where m.user_id=uid and u.phone_confirmed_at is not null)
    then raise exception 'Verified membership required'; end if;
  perform pg_advisory_xact_lock(661053, w-date '2000-01-01');
  if w <> rc.rv_week_start(clock_timestamp()) then raise exception 'Voting week ended'; end if;
  if not exists (select 1 from rc.rv_weekly_photos p where p.id=p_photo_id and p.week_start=w and p.published
    and exists(select 1 from storage.objects o where o.bucket_id='royal-one-media' and o.name=p.object_path))
    then raise exception 'Photo not eligible'; end if;
  insert into rc.rv_weekly_votes(week_start,voter_user_id,photo_id) values(w,uid,p_photo_id)
    on conflict(week_start,voter_user_id) do nothing;
  return public.rv_weekly_photo_status();
end $$;
revoke all on function public.rv_weekly_photo_vote(uuid) from public,anon,authenticated;
grant execute on function public.rv_weekly_photo_vote(uuid) to authenticated;

create function rc.rv_weekly_photo_settle() returns integer
language plpgsql security definer set search_path = '' as $$
declare w date; winner record; inserted_count integer; settled integer:=0;
begin
  for w in select distinct p.week_start from rc.rv_weekly_photos p
    where p.week_start<rc.rv_week_start(clock_timestamp())
      and not exists(select 1 from rc.rv_weekly_results r where r.week_start=p.week_start)
    order by p.week_start
  loop
    perform pg_advisory_xact_lock(661053,w-date '2000-01-01');
    if exists(select 1 from rc.rv_weekly_results r where r.week_start=w) then continue; end if;
    select p.id,p.owner_user_id,count(v.photo_id) as n into winner
      from rc.rv_weekly_photos p join rc.rv_weekly_votes v on v.week_start=p.week_start and v.photo_id=p.id
      where p.week_start=w and p.published
      and exists(select 1 from storage.objects o where o.bucket_id='royal-one-media' and o.name=p.object_path)
      group by p.id,p.owner_user_id,p.created_at order by count(v.photo_id) desc,p.created_at,p.id limit 1;
    if not found then
      insert into rc.rv_weekly_results(week_start,votes,bonus_tickets) values(w,0,0);
    else
      -- Use the same signup baseline and ledger convention as rc_claim_daily.
      insert into rc.wallets(user_id,tickets) values(winner.owner_user_id,20) on conflict(user_id) do nothing;
      perform 1 from rc.wallets where user_id=winner.owner_user_id for update;
      insert into rc.ledger(user_id,event_key,ticket_delta) values(winner.owner_user_id,'signup',20) on conflict do nothing;
      insert into rc.ledger(user_id,event_key,ticket_delta) values(winner.owner_user_id,'rv-photo-week:'||w::text,5000) on conflict do nothing;
      get diagnostics inserted_count = row_count;
      if inserted_count=1 then update rc.wallets set tickets=tickets+5000 where user_id=winner.owner_user_id; end if;
      insert into rc.rv_weekly_results(week_start,photo_id,votes,bonus_tickets) values(w,winner.id,winner.n,5000);
    end if;
    settled:=settled+1;
  end loop;
  return settled;
end $$;
revoke all on function rc.rv_weekly_photo_settle() from public,anon,authenticated;

create extension if not exists pg_cron with schema pg_catalog;
select cron.schedule('rv-weekly-photo-settlement','*/5 * * * *','select rc.rv_weekly_photo_settle()');
