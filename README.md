# Game Night

A mobile-friendly multiplayer game hub for UNO and Ludo, backed by Supabase Realtime.

## Run locally

```sh
npm install
npm run dev
```

Open Vite's printed LAN address on other devices. All devices need internet access to reach the hosted Supabase project.

## Games

- **UNO:** Classic and No Mercy, room codes, bots, live multiplayer.
- **Ludo:** up to four seats, configurable home entry (1 or 6), extra turn on six, safe squares, capture bonus, and exact finish. Choose each player’s pawn color, then use classic rules or Power Play with collectible shield, double-roll, and choose-your-number drops. Bots receive random unclaimed colors.
- Rooms can mix friends and bots. For Ludo, choose zero to three bots before creating a room.

## Vercel

Import the GitHub repository in Vercel. Use build command `npm run build`, output directory `dist`, and configure `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in Project Settings → Environment Variables. Redeploy after changing environment variables.

The publishable key is intended for browser use. Never add a Supabase secret or service-role key to the client environment.

## Supabase schema

Database schema changes are tracked in `supabase/migrations`. The multigame migration adds room game type and Ludo settings fields and limits Ludo rooms to four seats. Apply migrations with the Supabase CLI after reviewing/approving the hosted database change.
