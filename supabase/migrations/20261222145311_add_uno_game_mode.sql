alter table public.uno_rooms
  add column if not exists mode text not null default 'classic'
  check (mode in ('classic', 'no_mercy'));
