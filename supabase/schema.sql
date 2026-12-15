-- Run in Supabase SQL Editor.
create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'viewer' check (role in ('admin','viewer')),
  created_at timestamptz not null default now()
);
create table if not exists public.dairy_records (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('herd','milk','breeding','health','inventory','finance')),
  name text not null,
  tag text not null default '',
  date date,
  quantity text not null default '',
  unit text not null default '',
  amount text not null default '',
  notes text not null default '',
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.dairy_records enable row level security;
create policy "Users read own profile" on public.profiles for select to authenticated using (user_id=auth.uid());
create policy "Authenticated read records" on public.dairy_records for select to authenticated using (true);
create policy "Admins insert records" on public.dairy_records for insert to authenticated
with check (exists(select 1 from public.profiles p where p.user_id=auth.uid() and p.role='admin'));
create policy "Admins delete records" on public.dairy_records for delete to authenticated
using (exists(select 1 from public.profiles p where p.user_id=auth.uid() and p.role='admin'));
-- After registering your account, promote it using its UUID from Authentication > Users:
-- insert into public.profiles(user_id,role) values ('YOUR-AUTH-USER-UUID','admin')
-- on conflict(user_id) do update set role='admin';
-- Optional auto-create viewer profiles for new signups:
create or replace function public.create_profile_for_new_user()
returns trigger language plpgsql security definer set search_path=public as $$
begin insert into public.profiles(user_id,role) values(new.id,'viewer') on conflict do nothing; return new; end; $$;
drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile after insert on auth.users
for each row execute procedure public.create_profile_for_new_user();
