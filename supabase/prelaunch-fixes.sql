-- Lantern Tower: pre-launch fixes. Run this whole file once in the Supabase SQL Editor.
-- Safe to run more than once.

-- 1. Rate limits could be dodged by sending a fake X-Forwarded-For header.
--    Use the address Cloudflare sees (cf-connecting-ip), which a visitor can't fake.
create or replace function private.ip() returns text language sql stable set search_path='' as $$
  select coalesce(
    nullif(trim(current_setting('request.headers',true)::json->>'cf-connecting-ip'),''),
    nullif(trim(current_setting('request.headers',true)::json->>'x-real-ip'),''),
    nullif(trim(split_part(coalesce(current_setting('request.headers',true)::json->>'x-forwarded-for',''),',',1)),''),
    'unknown') $$;

-- 2. A ceiling on new lanterns from everyone together, so a script can't flood the database
--    even if it rotates addresses. 3000 a day is far above normal use.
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

-- 3. Let public_days hold game doors (the old rule only allowed Letter, Photo, Video, Voice,
--    so game-doors.sql would have failed).
alter table public.public_days drop constraint if exists public_days_kind_check;
alter table public.public_days add constraint public_days_kind_check check(kind in ('Letter','Photo','Video','Voice','Game'));

-- 4. The four game doors (same as game-doors.sql).
update public.public_days set kind='Game', title='Picture puzzle', message='Slide the tiles to put the tower back together.', link='slide', photo=null, updated_at=now() where day=10;
update public.public_days set kind='Game', title='Unscramble the word', message='', link='unscramble', photo=null, updated_at=now() where day=16;
update public.public_days set kind='Game', title='Find the pairs', message='Find the six pairs. No clock tonight.', link='memory', photo=null, updated_at=now() where day=18;
update public.public_days set kind='Game', title='Spot the difference', message='', link='spot', photo=null, updated_at=now() where day=19;

-- Check: should list days 10, 16, 18 and 19 as Game.
select day, kind, title from public.public_days where kind='Game' order by day;
