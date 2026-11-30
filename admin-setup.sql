-- ============================================================
-- Electric Body Admin — Supabase Setup
-- Run this in your Supabase project: SQL Editor → New Query
-- ============================================================

-- CLIENTS
create table if not exists clients (
  id           uuid primary key default gen_random_uuid(),
  first_name   text not null,
  last_name    text not null,
  email        text,
  phone        text,
  pkg_type     text not null default 'private' check (pkg_type in ('private','semi')),
  total_sessions integer not null default 10,
  start_date   date,
  notes        text,
  created_at   timestamptz default now()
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

-- INDEX for fast session lookups per client
create index if not exists sessions_client_id_idx on sessions(client_id);
create index if not exists sessions_date_idx on sessions(date);

-- ROW LEVEL SECURITY
-- Only signed-in admins can read or write data
alter table clients enable row level security;
alter table sessions enable row level security;

create policy "Authenticated users can manage clients"
  on clients for all
  to authenticated
  using (true)
  with check (true);

create policy "Authenticated users can manage sessions"
  on sessions for all
  to authenticated
  using (true)
  with check (true);

-- ============================================================
-- After running this SQL:
-- 1. Go to Authentication → Users → Add user
-- 2. Enter heatherbenes@electricbody.net and a password
-- 3. Open admin.html and add your Supabase URL + anon key
-- ============================================================
