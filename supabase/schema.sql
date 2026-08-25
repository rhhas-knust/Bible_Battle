-- Bible Battle V3 schema
-- Fresh install version matching the V3 frontend.
-- If you already have the V2 schema installed, use the V2 -> V3 migration
-- supplied in the project README instead of dropping/recreating your tables.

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
  streak integer not null default 0,
  correct_answers integer not null default 0,
  wrong_answers integer not null default 0,
  best_streak integer not null default 0,
  session_id text,
  finished_at timestamptz,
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
  verse text,
  explanation text,
  source_type text not null default 'manual',
  source_name text,
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table if not exists question_imports (
  id uuid primary key default gen_random_uuid(),
  file_name text not null,
  file_url text,
  status text not null default 'uploaded' check (status in ('uploaded','processing','review','approved','failed')),
  total_extracted integer not null default 0,
  total_valid integer not null default 0,
  total_review integer not null default 0,
  error_message text,
  created_at timestamptz not null default now(),
  imported_at timestamptz
);

create table if not exists room_questions (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references rooms(id) on delete cascade,
  question_id uuid not null references questions(id) on delete restrict,
  question_order integer not null,
  created_at timestamptz not null default now(),
  unique(room_id, question_order),
  unique(room_id, question_id)
);

create table if not exists answers (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references rooms(id) on delete cascade,
  player_id uuid not null references players(id) on delete cascade,
  room_question_id uuid not null references room_questions(id) on delete cascade,
  selected_answer text,
  is_correct boolean not null default false,
  points integer not null default 0,
  response_time_ms integer,
  created_at timestamptz not null default now(),
  unique(player_id, room_question_id)
);

create index if not exists questions_filter_idx on questions(topic,difficulty,book,chapter);
create index if not exists questions_source_idx on questions(source_type);
create index if not exists players_room_idx on players(room_id);
create index if not exists room_questions_room_idx on room_questions(room_id);
create index if not exists answers_room_idx on answers(room_id);
create index if not exists answers_player_idx on answers(player_id);
create unique index if not exists players_unique_room_name_idx on players(room_id, lower(name));

create or replace function update_question_timestamp()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end;
$$;

drop trigger if exists questions_updated_at on questions;
create trigger questions_updated_at before update on questions for each row execute function update_question_timestamp();

alter table rooms enable row level security;
alter table players enable row level security;
alter table questions enable row level security;
alter table question_imports enable row level security;
alter table room_questions enable row level security;
alter table answers enable row level security;

drop policy if exists "rooms public read" on rooms;
create policy "rooms public read" on rooms for select using(true);
drop policy if exists "rooms public insert" on rooms;
create policy "rooms public insert" on rooms for insert with check(true);
drop policy if exists "rooms public update" on rooms;
create policy "rooms public update" on rooms for update using(true) with check(true);

drop policy if exists "players public read" on players;
create policy "players public read" on players for select using(true);
drop policy if exists "players public insert" on players;
create policy "players public insert" on players for insert with check(true);
drop policy if exists "players public update" on players;
create policy "players public update" on players for update using(true) with check(true);

drop policy if exists "questions public read" on questions;
create policy "questions public read" on questions for select using(true);
drop policy if exists "questions public insert" on questions;
create policy "questions public insert" on questions for insert with check(true);
drop policy if exists "questions public update" on questions;
create policy "questions public update" on questions for update using(true) with check(true);
drop policy if exists "questions public delete" on questions;
create policy "questions public delete" on questions for delete using(true);

drop policy if exists "question_imports public read" on question_imports;
create policy "question_imports public read" on question_imports for select using(true);
drop policy if exists "question_imports public insert" on question_imports;
create policy "question_imports public insert" on question_imports for insert with check(true);
drop policy if exists "question_imports public update" on question_imports;
create policy "question_imports public update" on question_imports for update using(true) with check(true);

drop policy if exists "room_questions public read" on room_questions;
create policy "room_questions public read" on room_questions for select using(true);
drop policy if exists "room_questions public insert" on room_questions;
create policy "room_questions public insert" on room_questions for insert with check(true);
drop policy if exists "room_questions public delete" on room_questions;
create policy "room_questions public delete" on room_questions for delete using(true);

drop policy if exists "answers public read" on answers;
create policy "answers public read" on answers for select using(true);
drop policy if exists "answers public insert" on answers;
create policy "answers public insert" on answers for insert with check(true);

do $$ begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='rooms') then alter publication supabase_realtime add table rooms; end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='players') then alter publication supabase_realtime add table players; end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='room_questions') then alter publication supabase_realtime add table room_questions; end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='answers') then alter publication supabase_realtime add table answers; end if;
end $$;

create or replace view room_leaderboard as
select p.id,p.room_id,p.name,p.score,p.answered,p.correct_answers,p.wrong_answers,p.streak,p.best_streak,
case when p.answered=0 then 0 else round((p.correct_answers::numeric/p.answered::numeric)*100,1) end as accuracy
from players p;

-- Prototype policies are intentionally permissive. Tighten them and move
-- authoritative scoring server-side before public production use.
