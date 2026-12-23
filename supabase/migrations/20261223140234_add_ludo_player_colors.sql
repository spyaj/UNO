create or replace function public.join_ludo_room(
  room_code text,
  player_id text,
  player_name text,
  player_color text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  room_row public.uno_rooms%rowtype;
  player_list jsonb;
begin
  select * into room_row from public.uno_rooms where code = upper(room_code) for update;
  if not found then return jsonb_build_object('ok', false, 'reason', 'missing'); end if;
  if room_row.game is not null then return jsonb_build_object('ok', false, 'reason', 'started'); end if;
  if room_row.game_type <> 'ludo' then return jsonb_build_object('ok', false, 'reason', 'wrong_game'); end if;
  if lower(player_color) not in ('red', 'green', 'yellow', 'blue') then
    return jsonb_build_object('ok', false, 'reason', 'bad_color');
  end if;
  player_list := coalesce(room_row.players, '[]'::jsonb);
  if jsonb_array_length(player_list) >= 4 then return jsonb_build_object('ok', false, 'reason', 'full'); end if;
  if exists (
    select 1 from jsonb_array_elements(player_list) p
    where lower(coalesce(p->>'color', '')) = lower(player_color)
  ) then return jsonb_build_object('ok', false, 'reason', 'color_taken'); end if;
  update public.uno_rooms
    set players = player_list || jsonb_build_array(jsonb_build_object(
      'id', player_id, 'name', left(player_name, 40), 'color', lower(player_color)
    )), updated_at = now()
    where code = room_row.code;
  return jsonb_build_object('ok', true);
end;
$$;

grant execute on function public.join_ludo_room(text, text, text, text) to anon, authenticated;
