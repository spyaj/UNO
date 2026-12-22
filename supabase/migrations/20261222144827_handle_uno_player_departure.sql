create or replace function public.leave_uno_room(room_code text, player_id text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  r public.uno_rooms%rowtype;
  old_players jsonb;
  new_players jsonb;
  new_hands jsonb;
  departing_index integer;
  old_turn integer;
  new_count integer;
  new_game jsonb;
  leaving_name text;
begin
  select * into r from public.uno_rooms where code = upper(room_code) for update;
  if not found then return jsonb_build_object('ok', false, 'reason', 'missing'); end if;
  old_players := coalesce(r.players, '[]'::jsonb);
  select (x.ordinality - 1)::integer, x.value->>'name'
    into departing_index, leaving_name
    from jsonb_array_elements(old_players) with ordinality x(value, ordinality)
    where x.value->>'id' = player_id;
  if departing_index is null then return jsonb_build_object('ok', true); end if;
  select coalesce(jsonb_agg(x.value order by x.ordinality), '[]'::jsonb)
    into new_players from jsonb_array_elements(old_players) with ordinality x(value, ordinality)
    where x.ordinality - 1 <> departing_index;
  new_count := jsonb_array_length(new_players);
  new_game := r.game;
  if new_game is not null then
    select coalesce(jsonb_agg(x.value order by x.ordinality), '[]'::jsonb)
      into new_hands from jsonb_array_elements(coalesce(new_game->'hands','[]'::jsonb)) with ordinality x(value, ordinality)
      where x.ordinality - 1 <> departing_index;
    old_turn := coalesce((new_game->>'turn')::integer, 0);
    if departing_index < old_turn then old_turn := old_turn - 1; end if;
    old_turn := greatest(0, least(old_turn, new_count - 1));
    new_game := jsonb_set(jsonb_set(new_game, '{players}', new_players), '{hands}', new_hands);
    new_game := jsonb_set(new_game, '{turn}', to_jsonb(old_turn));
    if new_count < 2 then
      new_game := jsonb_set(new_game, '{status}', to_jsonb('over'::text));
      if new_count = 1 then new_game := jsonb_set(new_game, '{winner}', to_jsonb(0)); end if;
      new_game := jsonb_set(new_game, '{message}', to_jsonb(coalesce(leaving_name, 'A player') || ' left the room. The game is over.'));
    else
      new_game := jsonb_set(new_game, '{message}', to_jsonb(coalesce(leaving_name, 'A player') || ' left the room.'));
    end if;
  end if;
  update public.uno_rooms set players = new_players, game = new_game, updated_at = now() where code = r.code;
  return jsonb_build_object('ok', true, 'remaining', new_count);
end;
$$;

grant execute on function public.leave_uno_room(text, text) to anon, authenticated;
