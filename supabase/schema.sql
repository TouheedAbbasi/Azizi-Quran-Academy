-- AQA Phase 1: profiles + roles. Run once in Supabase -> SQL Editor.

create table if not exists public.profiles (
  id         uuid primary key references auth.users(id) on delete cascade,
  full_name  text not null default '',
  role       text not null default 'student' check (role in ('student','teacher','admin')),
  is_active  boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- Admin check (security definer avoids recursive RLS on profiles)
create or replace function public.is_admin() returns boolean
language sql security definer stable set search_path = public as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and is_active
  );
$$;

drop policy if exists "read own profile" on public.profiles;
drop policy if exists "admin read all"   on public.profiles;
drop policy if exists "admin update all" on public.profiles;

create policy "read own profile" on public.profiles
  for select using (auth.uid() = id);
create policy "admin read all" on public.profiles
  for select using (public.is_admin());
create policy "admin update all" on public.profiles
  for update using (public.is_admin()) with check (public.is_admin());
-- No self-update policy: users cannot change their own role.

-- Every new auth user gets a profile; role is ALWAYS 'student' (never trusted from client).
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', ''));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- After creating your first user in Dashboard -> Authentication -> Users,
-- make that user the admin (change the email):
-- update public.profiles set role = 'admin', full_name = 'Admin'
--   where id = (select id from auth.users where email = 'admin@example.com');
