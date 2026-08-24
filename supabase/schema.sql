-- Bible Battle V2 database schema
-- Run this in Supabase SQL Editor.

create extension if not exists pgcrypto;

create table if not exists rooms (
  id uuid primary key default gen_random_uuid(),
  room_code text unique not null,
  host_name text not null,
  status text not null default 'lobby' check (status in ('lobby','started','finished')),
  config jsonb not null default '{}'::jsonb,
  started_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists players (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references rooms(id) on delete cascade,
  name text not null,
  is_host boolean not null default false,
  score integer not null default 0,
  answered integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists questions (
  id uuid primary key default gen_random_uuid(),
  topic text not null,
  difficulty text not null check (difficulty in ('Easy','Medium','Hard')),
  book text,
  chapter integer,
  question text not null,
  options jsonb not null,
  answer text not null,
  reference text,
  created_at timestamptz not null default now()
);

create index if not exists questions_topic_difficulty_idx on questions(topic,difficulty);
create index if not exists players_room_idx on players(room_id);

-- Development policy: open access so the prototype works without authentication.
-- Tighten these policies before using this publicly at scale.
alter table rooms enable row level security;
alter table players enable row level security;
alter table questions enable row level security;

drop policy if exists "rooms public read" on rooms;
create policy "rooms public read" on rooms for select using (true);
drop policy if exists "rooms public insert" on rooms;
create policy "rooms public insert" on rooms for insert with check (true);
drop policy if exists "rooms public update" on rooms;
create policy "rooms public update" on rooms for update using (true);

drop policy if exists "players public read" on players;
create policy "players public read" on players for select using (true);
drop policy if exists "players public insert" on players;
create policy "players public insert" on players for insert with check (true);
drop policy if exists "players public update" on players;
create policy "players public update" on players for update using (true);

drop policy if exists "questions public read" on questions;
create policy "questions public read" on questions for select using (true);

-- Realtime: add these tables to the publication if they are not already there.
alter publication supabase_realtime add table rooms;
alter publication supabase_realtime add table players;
