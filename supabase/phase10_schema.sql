-- AQA Phase 10: open student sign-up (no admin approval needed).
-- Run AFTER phase5_schema.sql.
-- Safe because the role is ALWAYS 'student' for new accounts (never taken from the app).
-- Teachers/admins are promoted only by an admin.

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, full_name, email, is_active, approval)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', ''),
          coalesce(new.email, ''), true, 'approved');
  return new;
end;
$$;

-- Approve students who signed up earlier and are still waiting.
update public.profiles set approval = 'approved', is_active = true
where approval = 'pending' and role = 'student';
