# PesoTrack with Supabase

## Setup
1. In Supabase, open **SQL Editor**, paste `supabase-schema.sql`, and run it.
2. Copy `.env.example` to `.env`.
3. Set `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` from the Supabase Connect dialog.
4. Run `npm install` and `npm start`.
5. Open http://localhost:3000.

## Important security design
- User passwords are not stored in `public.useraccount`; Supabase Auth stores and hashes credentials in `auth.users`.
- `public.useraccount.userid` matches `auth.users.id`.
- Row Level Security restricts every account to its own rows.
- Never put a Supabase secret/service-role key in browser code or this `.env` for this app.

## Data migration note
This version no longer reads previous localStorage data. Existing test entries should be re-entered after signing in.
