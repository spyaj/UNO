-- Run this in the Supabase SQL editor to enable online two-player rooms.
create table if not exists public.uno_rooms (
  code text primary key check (length(code) = 5),
  host_id uuid not null,
  players jsonb not null default '[]'::jsonb,
  game jsonb,
  updated_at timestamptz not null default now()
);
alter table public.uno_rooms enable row level security;
-- These intentionally allow room codes to act as invitations. Use rate limits and
-- stronger identity checks before exposing a public competitive service.
create policy "read rooms by code" on public.uno_rooms for select using (true);
create policy "create rooms" on public.uno_rooms for insert with check (true);
create policy "update rooms" on public.uno_rooms for update using (true) with check (true);
alter publication supabase_realtime add table public.uno_rooms;
