-- The Lantern Tower: database setup for Supabase (free plan).
-- Already applied to the "Latern Tower 1" project. Kept here so the setup can be rebuilt.

create extension if not exists pgcrypto with schema extensions;

create table public.lanterns(
  id text primary key,
  to_name text not null default 'you',
  from_name text not null default 'a friend',
  days jsonb not null default '[]'::jsonb,
  pin_hash text,
  pin_fails int not null default 0,
  pin_locked_until timestamptz,
  created_ip text,
  hidden boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
-- hashed device keys: every device holding one can edit that lantern
create table public.lantern_keys(
  lantern_id text not null references public.lanterns(id) on delete cascade,
  key_hash text not null,
  created_at timestamptz not null default now(),
  primary key(lantern_id,key_hash)
);
-- the calendar everyone sees under "Open the calendar" (edit it in the Table Editor)
create table public.public_days(
  day int primary key check(day between 1 and 24),
  kind text not null default 'Letter' check(kind in ('Letter','Photo','Video','Voice','Game')),
  title text not null default '',
  message text not null default '',
  photo text,
  link text,
  updated_at timestamptz not null default now()
);
create table public.rate_events(ip text not null, action text not null, at timestamptz not null default now());
create index rate_events_lookup on public.rate_events(ip,action,at);

alter table public.lanterns enable row level security;
alter table public.lantern_keys enable row level security;
alter table public.public_days enable row level security;
alter table public.rate_events enable row level security;
create policy "public calendar is readable" on public.public_days for select to anon, authenticated using (true);
-- lanterns, keys and rate_events have no policies: they are reached only through the functions below

create schema if not exists private;
create or replace function private.ip() returns text language sql stable set search_path='' as $$
  select coalesce(
    nullif(trim(current_setting('request.headers',true)::json->>'cf-connecting-ip'),''),
    nullif(trim(current_setting('request.headers',true)::json->>'x-real-ip'),''),
    nullif(trim(split_part(coalesce(current_setting('request.headers',true)::json->>'x-forwarded-for',''),',',1)),''),
    'unknown') $$;
create or replace function private.hash(k text) returns text language sql immutable set search_path='' as $$
  select encode(extensions.digest(k,'sha256'),'hex') $$;
create or replace function private.rate(p_action text,p_max int,p_window interval) returns void language plpgsql security definer set search_path='' as $$
declare n int; v_ip text:=private.ip();
begin
  delete from public.rate_events where at < now()-interval '2 days';
  select count(*) into n from public.rate_events r where r.ip=v_ip and r.action=p_action and r.at>now()-p_window;
  if n>=p_max then raise exception 'Too many tries. Please wait a little and try again.'; end if;
  insert into public.rate_events(ip,action) values(v_ip,p_action);
end $$;
create or replace function private.check_days(p_days jsonb) returns void language plpgsql immutable set search_path='' as $$
begin
  if jsonb_typeof(p_days)<>'array' or jsonb_array_length(p_days)>24 then raise exception 'Bad calendar data'; end if;
  if octet_length(p_days::text)>250000 then raise exception 'This calendar is too long. Shorten some letters.'; end if;
end $$;
create or replace function private.owner_ok(p_id text,p_key text) returns boolean language sql stable security definer set search_path='' as $$
  select length(coalesce(p_key,''))>=32 and exists(select 1 from public.lantern_keys where lantern_id=p_id and key_hash=private.hash(p_key)) $$;
create or replace function private.is_service() returns boolean language sql stable set search_path='' as $$
  select coalesce(current_setting('request.jwt.claims',true)::json->>'role','')='service_role' $$;

-- called by the site
create or replace function public.create_lantern(p_key text,p_to text,p_from text,p_days jsonb) returns text language plpgsql security definer set search_path='' as $$
declare new_id text; abc text:='abcdefghjkmnpqrstuvwxyz23456789'; i int;
begin
  if length(coalesce(p_key,''))<32 then raise exception 'Bad key'; end if;
  if (select count(*) from public.lanterns where created_at>now()-interval '1 day')>=3000 then
    raise exception 'The tower is very busy right now. Please try again tomorrow.'; end if;
  perform private.rate('create',15,interval '1 day');
  perform private.check_days(p_days);
  loop
    new_id:='';
    for i in 1..8 loop new_id:=new_id||substr(abc,1+(get_byte(extensions.gen_random_bytes(1),0)%length(abc)),1); end loop;
    exit when not exists(select 1 from public.lanterns where id=new_id);
  end loop;
  insert into public.lanterns(id,to_name,from_name,days,created_ip) values(new_id,left(coalesce(p_to,'you'),60),left(coalesce(p_from,'a friend'),60),p_days,private.ip());
  insert into public.lantern_keys(lantern_id,key_hash) values(new_id,private.hash(p_key));
  return new_id;
end $$;
create or replace function public.get_lantern(p_id text) returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object('id',id,'to',to_name,'from',from_name,'days',days,'updated',updated_at) from public.lanterns where id=p_id and not hidden $$;
create or replace function public.update_lantern(p_id text,p_key text,p_to text,p_from text,p_days jsonb) returns timestamptz language plpgsql security definer set search_path='' as $$
declare t timestamptz;
begin
  if not private.owner_ok(p_id,p_key) then raise exception 'You can only edit lanterns you made.'; end if;
  perform private.check_days(p_days);
  update public.lanterns set to_name=left(coalesce(p_to,'you'),60),from_name=left(coalesce(p_from,'a friend'),60),days=p_days,updated_at=now() where id=p_id returning updated_at into t;
  return t;
end $$;
-- another device: the private edit link carries the key; this checks it before the device saves it
create or replace function public.check_owner(p_id text,p_key text) returns boolean language plpgsql security definer set search_path='' as $$
begin
  perform private.rate('owner',30,interval '1 hour');
  if length(coalesce(p_key,''))<32 then return false; end if;
  return private.owner_ok(p_id,p_key) and exists(select 1 from public.lanterns where id=p_id and not hidden);
end $$;
revoke all on function public.check_owner(text,text) from public;
grant execute on function public.check_owner(text,text) to anon,authenticated;
-- the old PIN flow was replaced by edit links
drop function if exists public.set_pin(text,text,text);
drop function if exists public.claim_lantern(text,text,text);
create or replace function public.hide_lantern(p_id text,p_key text) returns boolean language plpgsql security definer set search_path='' as $$
begin
  if not private.owner_ok(p_id,p_key) then raise exception 'You can only remove lanterns you made.'; end if;
  update public.lanterns set hidden=true,days='[]'::jsonb,updated_at=now() where id=p_id;
  return true;
end $$;
-- used only by the media function (service role)
create or replace function public.media_check(p_id text,p_key text) returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
  if not private.is_service() then raise exception 'Not allowed'; end if;
  return jsonb_build_object('owner',private.owner_ok(p_id,p_key),
    'total',coalesce((select sum((o.metadata->>'size')::bigint) from storage.objects o where o.bucket_id='media'),0),
    'mine',coalesce((select count(*) from storage.objects o where o.bucket_id='media' and o.name like p_id||'/%'),0));
end $$;

-- photos and voice notes: public to read, written only by the media function
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('media','media',true,4194304,array['image/jpeg','image/webp','image/png','audio/webm','audio/ogg','audio/mpeg','audio/mp4','audio/aac','audio/wav','audio/x-m4a'])
on conflict (id) do nothing;

-- visitor counts: an anonymous random id per browser, no names, no IPs stored here
create table if not exists private.visitors(vid text primary key,first_seen timestamptz not null default now(),last_seen timestamptz not null default now(),visits int not null default 1,days int not null default 1,gift_opens int not null default 0);
create table if not exists private.visit_days(day date not null,vid text not null,primary key(day,vid));
alter table private.visitors enable row level security;
alter table private.visit_days enable row level security;
create or replace function public.track_visit(p_vid text,p_kind text) returns void language plpgsql security definer set search_path='' as $$
declare new_day boolean;
begin
  if p_vid is null or p_vid !~ '^[a-z0-9]{16,40}$' then return; end if;
  perform private.rate('visit',60,interval '1 hour');
  insert into private.visit_days(day,vid) values((now() at time zone 'Asia/Kolkata')::date,p_vid) on conflict do nothing;
  get diagnostics new_day = row_count;
  insert into private.visitors as v(vid,gift_opens) values(p_vid,case when p_kind='gift' then 1 else 0 end)
  on conflict(vid) do update set last_seen=now(),visits=v.visits+1,days=v.days+case when new_day then 1 else 0 end,gift_opens=v.gift_opens+case when p_kind='gift' then 1 else 0 end;
end $$;
revoke all on function public.track_visit(text,text) from public;
grant execute on function public.track_visit(text,text) to anon,authenticated;
-- run "select * from private.visitor_stats;" in the SQL Editor to see the numbers
create or replace view private.visitor_stats as
select (select count(*) from private.visitors) as visitors,
       (select count(*) from private.visitors where days>1) as came_back_another_day,
       (select coalesce(sum(visits),0) from private.visitors) as total_visits,
       (select count(*) from private.visitors where gift_opens>0) as opened_a_gift_link,
       (select count(*) from private.visit_days where day=(now() at time zone 'Asia/Kolkata')::date) as visitors_today,
       (select count(*) from public.lanterns where not hidden) as lanterns_made;
