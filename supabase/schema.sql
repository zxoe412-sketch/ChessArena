create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  avatar_url text,
  created_at timestamptz not null default now(),
  constraint username_format check (username is null or username ~ '^[A-Za-z0-9_]{3,20}$')
);

create table if not exists public.ratings (
  user_id uuid references auth.users(id) on delete cascade,
  pool text not null check (pool in ('rapid','classical')),
  rating integer not null default 1200,
  games integer not null default 0,
  wins integer not null default 0,
  draws integer not null default 0,
  losses integer not null default 0,
  primary key(user_id,pool)
);

create table if not exists public.chess_games (
  id uuid primary key default gen_random_uuid(),
  white_id uuid references auth.users(id),
  black_id uuid references auth.users(id),
  minutes integer not null check (minutes in (1,3,5,10,15,20)),
  pool text not null check (pool in ('rapid','classical')),
  fen text not null default 'start',
  pgn text not null default '',
  status text not null default 'active',
  white_ms bigint,
  black_ms bigint,
  created_at timestamptz not null default now()
);

create table if not exists public.chess_queue (
  user_id uuid primary key references auth.users(id) on delete cascade,
  minutes integer not null check (minutes in (1,3,5,10,15,20)),
  pool text not null check (pool in ('rapid','classical')),
  joined_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.ratings enable row level security;
alter table public.chess_games enable row level security;
alter table public.chess_queue enable row level security;

create policy "profiles read" on public.profiles for select using (true);
create policy "profile insert own" on public.profiles for insert with check (auth.uid()=id);
create policy "profile update own" on public.profiles for update using (auth.uid()=id) with check (auth.uid()=id);
create policy "ratings read" on public.ratings for select using (true);
create policy "game participants read" on public.chess_games for select using (auth.uid()=white_id or auth.uid()=black_id);
create policy "queue read own" on public.chess_queue for select using (auth.uid()=user_id);
create policy "queue insert own" on public.chess_queue for insert with check (auth.uid()=user_id);
create policy "queue delete own" on public.chess_queue for delete using (auth.uid()=user_id);

create or replace function public.join_chess_queue(p_minutes integer, p_pool text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare
  v_user uuid := auth.uid();
  v_opponent uuid;
  v_game uuid;
begin
  if v_user is null then raise exception 'Authentication required'; end if;
  if p_minutes not in (1,3,5,10,15,20) then raise exception 'Invalid time'; end if;
  if p_pool not in ('rapid','classical') then raise exception 'Invalid pool'; end if;
  if (p_minutes <= 5 and p_pool <> 'rapid') or (p_minutes >= 10 and p_pool <> 'classical') then
    raise exception 'Time and rating pool mismatch';
  end if;
  insert into chess_queue(user_id,minutes,pool) values(v_user,p_minutes,p_pool)
  on conflict(user_id) do update set minutes=excluded.minutes,pool=excluded.pool,joined_at=now();

  select user_id into v_opponent from chess_queue
  where user_id <> v_user and minutes=p_minutes and pool=p_pool
  order by joined_at for update skip locked limit 1;

  if v_opponent is null then return jsonb_build_object('status','queued'); end if;
  delete from chess_queue where user_id in (v_user,v_opponent);
  insert into chess_games(white_id,black_id,minutes,pool,status)
  values(v_opponent,v_user,p_minutes,p_pool,'active') returning id into v_game;
  return jsonb_build_object('status','matched','game_id',v_game,'color','black');
end $$;

create or replace function public.leave_chess_queue()
returns void language sql security definer set search_path=public
as $$ delete from chess_queue where user_id=auth.uid(); $$;

grant execute on function public.join_chess_queue(integer,text) to authenticated;
grant execute on function public.leave_chess_queue() to authenticated;

