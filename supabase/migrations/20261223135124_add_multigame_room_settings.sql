alter table public.uno_rooms
  add column if not exists game_type text not null default 'uno'
    check (game_type in ('uno', 'ludo')),
  add column if not exists settings jsonb not null default '{}'::jsonb;

create or replace function public.join_uno_room(room_code text, player_id text, player_name text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  room_row public.uno_rooms%rowtype;
  player_list jsonb;
  seat_limit integer;
begin
  select * into room_row from public.uno_rooms where code = upper(room_code) for update;
  if not found then return jsonb_build_object('ok', false, 'reason', 'missing'); end if;
  if room_row.game is not null then return jsonb_build_object('ok', false, 'reason', 'started'); end if;
  player_list := coalesce(room_row.players, '[]'::jsonb);
  seat_limit := case when room_row.game_type = 'ludo' then 4 else 6 end;
  if jsonb_array_length(player_list) >= seat_limit then return jsonb_build_object('ok', false, 'reason', 'full'); end if;
  update public.uno_rooms
    set players = player_list || jsonb_build_array(jsonb_build_object('id', player_id, 'name', left(player_name, 40))),
        updated_at = now()
    where code = room_row.code;
  return jsonb_build_object('ok', true);
end;
$$;
