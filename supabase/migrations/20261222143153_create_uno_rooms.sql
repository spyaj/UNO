create table if not exists public.uno_rooms (
  code text primary key check (length(code) = 5),
  host_id uuid not null,
  players jsonb not null default '[]'::jsonb,
  game jsonb,
  updated_at timestamptz not null default now()
);

alter table public.uno_rooms enable row level security;

drop policy if exists "read rooms by code" on public.uno_rooms;
create policy "read rooms by code" on public.uno_rooms
  for select using (true);

drop policy if exists "create rooms" on public.uno_rooms;
create policy "create rooms" on public.uno_rooms
  for insert with check (true);

drop policy if exists "update rooms" on public.uno_rooms;
create policy "update rooms" on public.uno_rooms
  for update using (true) with check (true);

do $$
begin
  alter publication supabase_realtime add table public.uno_rooms;
exception
  when duplicate_object then null;
end $$;
