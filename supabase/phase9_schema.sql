-- AQA Phase 9: batch timing/type, timing preference on applications.
-- Run AFTER phase2_schema.sql and phase6_schema.sql.

alter table public.academy_batches add column if not exists timing text not null default '';
alter table public.academy_batches add column if not exists batch_type text not null default ''
  check (batch_type in ('','half','full'));

alter table public.applications add column if not exists timing text not null default ''
  check (char_length(timing) <= 80);
alter table public.applications add column if not exists batch_type text not null default ''
  check (batch_type in ('','half','full'));

-- Founder account (Qari Abdul Rab Azizi) = full control. Replace the email, then run:
-- update public.profiles set role = 'admin', approval = 'approved', is_active = true,
--   full_name = 'Qari Abdul Rab Azizi' where email = 'FOUNDER_EMAIL_HERE';
