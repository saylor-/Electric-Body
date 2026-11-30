-- ============================================================
-- Electric Body Admin — Supabase Setup
-- Run this in your Supabase project: SQL Editor → New Query
-- ============================================================

-- CLIENTS
create table if not exists clients (
  id             uuid primary key default gen_random_uuid(),
  first_name     text not null,
  last_name      text not null,
  email          text,
  phone          text,
  pkg_type       text not null default 'private' check (pkg_type in ('private','semi')),
  total_sessions integer not null default 8,
  start_date     date,
  vest_size      text,
  bottom_size    text,
  recurring_days text[],     -- e.g. ARRAY['Tuesday','Thursday']
  recurring_time time,       -- e.g. '09:00'
  recurring_trainer text,
  notes          text,
  created_at     timestamptz default now()
);

-- SESSIONS
create table if not exists sessions (
  id         uuid primary key default gen_random_uuid(),
  client_id  uuid not null references clients(id) on delete cascade,
  date       date not null,
  trainer    text not null,
  notes      text,
  created_at timestamptz default now()
);

-- PACKAGES (renewal history)
create table if not exists packages (
  id             uuid primary key default gen_random_uuid(),
  client_id      uuid not null references clients(id) on delete cascade,
  date           date not null,
  pkg_type       text not null default 'private',
  total_sessions integer not null,
  notes          text,
  created_at     timestamptz default now()
);

-- INDEXES
create index if not exists sessions_client_id_idx on sessions(client_id);
create index if not exists sessions_date_idx on sessions(date);
create index if not exists packages_client_id_idx on packages(client_id);

-- ============================================================
-- ROW LEVEL SECURITY
-- NOTE: Temporarily allows unauthenticated (anon) access while
-- auth is not yet set up. Once login is added, replace these
-- policies with the "authenticated only" versions below.
-- ============================================================
alter table clients  enable row level security;
alter table sessions enable row level security;
alter table packages enable row level security;

-- TEMPORARY — open to anon while auth is not set up
create policy "Setup mode — anon and authenticated can manage clients"
  on clients for all
  to anon, authenticated
  using (true)
  with check (true);

create policy "Setup mode — anon and authenticated can manage sessions"
  on sessions for all
  to anon, authenticated
  using (true)
  with check (true);

create policy "Setup mode — anon and authenticated can manage packages"
  on packages for all
  to anon, authenticated
  using (true)
  with check (true);

-- ============================================================
-- ONCE AUTH IS WIRED UP — replace the policies above with:
-- ============================================================
-- drop policy "Setup mode — anon and authenticated can manage clients" on clients;
-- drop policy "Setup mode — anon and authenticated can manage sessions" on sessions;
-- drop policy "Setup mode — anon and authenticated can manage packages" on packages;
--
-- create policy "Authenticated users can manage clients"
--   on clients for all to authenticated using (true) with check (true);
-- create policy "Authenticated users can manage sessions"
--   on sessions for all to authenticated using (true) with check (true);
-- create policy "Authenticated users can manage packages"
--   on packages for all to authenticated using (true) with check (true);
-- ============================================================
