# UNO Classic Online

A up to six-player browser UNO game with Supabase Realtime rooms and a local bot demo.

## Run locally

```sh
npm install
npm run dev
```

For a second device on the same network, open the LAN address Vite prints (for example `http://192.168.x.x:5173`) on both devices. Both need internet access to reach the hosted Supabase project. A room code is shared between players; the app is not limited to your local network.

## Deploy on Vercel

1. Push this project to a GitHub repository.
2. In Vercel, choose **Add New → Project** and import that repository. Vercel detects Vite automatically; keep the default build command `npm run build` and output directory `dist`.
3. In **Project Settings → Environment Variables**, add:
   - `VITE_SUPABASE_URL` = `https://tzveyxqtaxywtnhqhbeu.supabase.co`
   - `VITE_SUPABASE_ANON_KEY` = your Supabase publishable key
4. Deploy (or redeploy after adding the variables). Share the Vercel URL with your friend.

The publishable key is intended for browser use; never put a Supabase secret/service-role key in Vercel client environment variables. The hosted `uno_rooms` schema and join function are managed by migrations in `supabase/migrations`.

## Features

- Room codes for up to six players with live room updates
- Number, skip, reverse, draw two, wild, and wild draw four cards
- Draw-card choice, playable-card highlighting, color picker, UNO call, and win screen
- Local bot demo

Room rows currently use open prototype policies. Add authentication and stricter server-side move validation before making this a public competitive game.
