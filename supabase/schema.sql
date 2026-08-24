-- Bible Battle V3 schema. Run once in Supabase SQL Editor.
create extension if not exists pgcrypto;
create table if not exists rooms (id uuid primary key default gen_random_uuid(), room_code text unique not null, host_name text not null, status text not null default 'lobby' check(status in('lobby','started','finished')), config jsonb not null default '{}'::jsonb, started_at timestamptz, created_at timestamptz not null default now());
create table if not exists players (id uuid primary key default gen_random_uuid(), room_id uuid not null references rooms(id) on delete cascade, name text not null, is_host boolean not null default false, score integer not null default 0, answered integer not null default 0, streak integer not null default 0, created_at timestamptz not null default now());
create table if not exists questions (id uuid primary key default gen_random_uuid(), topic text not null, difficulty text not null check(difficulty in('Easy','Medium','Hard')), book text, chapter integer, question text not null, options jsonb not null, answer text not null, reference text, explanation text, created_at timestamptz not null default now());
alter table players add column if not exists streak integer not null default 0;
alter table questions add column if not exists explanation text;
create index if not exists questions_filter_idx on questions(topic,difficulty,book,chapter);
create index if not exists players_room_idx on players(room_id);
create unique index if not exists players_unique_room_name_idx on players(room_id, lower(name));
alter table rooms enable row level security; alter table players enable row level security; alter table questions enable row level security;
drop policy if exists "rooms public read" on rooms; create policy "rooms public read" on rooms for select using(true);
drop policy if exists "rooms public insert" on rooms; create policy "rooms public insert" on rooms for insert with check(true);
drop policy if exists "rooms public update" on rooms; create policy "rooms public update" on rooms for update using(true);
drop policy if exists "players public read" on players; create policy "players public read" on players for select using(true);
drop policy if exists "players public insert" on players; create policy "players public insert" on players for insert with check(true);
drop policy if exists "players public update" on players; create policy "players public update" on players for update using(true);
drop policy if exists "players public delete" on players; create policy "players public delete" on players for delete using(true);
drop policy if exists "questions public read" on questions; create policy "questions public read" on questions for select using(true);
drop policy if exists "questions public insert" on questions; create policy "questions public insert" on questions for insert with check(true);
drop policy if exists "questions public update" on questions; create policy "questions public update" on questions for update using(true);
drop policy if exists "questions public delete" on questions; create policy "questions public delete" on questions for delete using(true);
do $$ begin
	if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'rooms') then
		alter publication supabase_realtime add table rooms;
	end if;
	if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'players') then
		alter publication supabase_realtime add table players;
	end if;
end $$;
-- For production, replace prototype public policies and move answer validation server-side.
