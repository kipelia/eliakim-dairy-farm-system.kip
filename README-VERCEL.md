# Eliakim Dairy Farm System: Vercel + Supabase

## Included
React + Vite source, original styling and Young Tech logo, Supabase auth/data integration, SQL schema and Vercel SPA rewrite.

## 1. Create Supabase project
Create a project at https://supabase.com. In SQL Editor, run `supabase/schema.sql`.

## 2. Configure authentication
In Supabase Authentication > URL Configuration:
- Site URL: your deployed Vercel URL
- Add redirect URL(s): `http://localhost:5173/**` and `https://YOUR-VERCEL-DOMAIN/**`
Enable Email OTP. This app sends a sign-in link by email.

## 3. Set administrator
Register/sign in once. In Authentication > Users, copy your user's UUID.
Run:
```sql
insert into public.profiles(user_id,role)
values ('YOUR-AUTH-USER-UUID','admin')
on conflict(user_id) do update set role='admin';
```
New accounts are viewer by default. Promote additional administrators only deliberately.

## 4. Deploy
- Extract ZIP and push the project to a GitHub repository.
- In Vercel, Import that repository.
- Framework preset: Vite. Build command `npm run build`; output directory `dist`.
- Add environment variables:
  - `VITE_SUPABASE_URL` = Supabase Project URL
  - `VITE_SUPABASE_ANON_KEY` = Supabase anon/public publishable key
- Deploy. Never put a Supabase service-role key in Vite environment variables.

## Local test
```bash
npm install
cp .env.example .env
# fill the two Supabase values
npm run dev
```

## Notes
- Vercel does not host the old AppDeploy backend routes. This ZIP replaces those calls with Supabase client calls and row-level security policies.
- SQL policies allow authenticated users to read records; only profile role `admin` can insert/delete.
- This is a prepared migration package, not a deployment. You must create/configure Supabase and connect Vercel/GitHub.
