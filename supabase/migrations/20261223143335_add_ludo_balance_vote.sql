create or replace function public.vote_ludo_balance(
  room_code text,
  offer_id text,
  voter_id text,
  approve boolean
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  room_row public.uno_rooms%rowtype;
  game_state jsonb;
  offer jsonb;
  votes jsonb;
  humans integer;
  yes_votes integer;
  no_votes integer;
  needed integer;
  now_ms bigint := (extract(epoch from clock_timestamp()) * 1000)::bigint;
begin
  select * into room_row from public.uno_rooms where code = upper(room_code) for update;
  if not found then return jsonb_build_object('ok', false, 'reason', 'room missing'); end if;
  if room_row.game_type <> 'ludo' or room_row.game is null then
    return jsonb_build_object('ok', false, 'reason', 'Ludo game not active');
  end if;
  game_state := room_row.game;
  if not exists (
    select 1 from jsonb_array_elements(coalesce(game_state->'players', '[]'::jsonb)) p
    where p->>'id' = voter_id and coalesce((p->>'bot')::boolean, false) = false
  ) then return jsonb_build_object('ok', false, 'reason', 'human player not found'); end if;
  offer := game_state->'balanceOffer';
  if offer->>'id' is distinct from offer_id or offer->>'status' <> 'voting'
      or coalesce((offer->>'expiresAt')::bigint, 0) <= now_ms then
    return jsonb_build_object('ok', false, 'reason', 'vote expired');
  end if;
  select count(*) into humans
    from jsonb_array_elements(coalesce(game_state->'players', '[]'::jsonb)) p
    where coalesce((p->>'bot')::boolean, false) = false;
  needed := floor(humans::numeric / 2)::integer + 1;
  votes := coalesce(offer->'votes', '{}'::jsonb) || jsonb_build_object(voter_id, approve);
  select count(*) filter (where value = 'true'::jsonb),
         count(*) filter (where value = 'false'::jsonb)
    into yes_votes, no_votes from jsonb_each(votes);
  offer := jsonb_set(offer, '{votes}', votes, true);
  if yes_votes >= needed then
    offer := jsonb_set(offer, '{status}', to_jsonb('active'::text), true);
    offer := jsonb_set(offer, '{activeUntil}', to_jsonb(now_ms + 60000), true);
  elsif no_votes >= needed then
    offer := jsonb_set(offer, '{status}', to_jsonb('declined'::text), true);
  end if;
  game_state := jsonb_set(game_state, '{balanceOffer}', offer, true);
  update public.uno_rooms set game = game_state, updated_at = now() where code = room_row.code;
  return jsonb_build_object('ok', true, 'game', game_state);
end;
$$;

grant execute on function public.vote_ludo_balance(text, text, text, boolean) to anon, authenticated;
