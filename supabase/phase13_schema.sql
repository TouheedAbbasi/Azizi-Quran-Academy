-- AQA Phase 13: admission fee payment on the application, public book titles.
-- Run AFTER phase6_schema.sql and phase11_schema.sql.

alter table public.applications add column if not exists pay_amount numeric(12,2) not null default 0
  check (pay_amount >= 0);
alter table public.applications add column if not exists pay_utr text not null default ''
  check (char_length(pay_utr) <= 40);
alter table public.applications add column if not exists pay_verified boolean not null default false;
create unique index if not exists applications_pay_utr_key
  on public.applications (upper(pay_utr)) where pay_utr <> '';

drop policy if exists "anyone can apply" on public.applications;
create policy "anyone can apply" on public.applications
  for insert to anon, authenticated with check (status = 'new' and pay_verified = false);

-- Guests may see the TITLES of published books (reading a book still needs a student login).
drop policy if exists "guests see book titles" on public.academy_materials;
create policy "guests see book titles" on public.academy_materials
  for select to anon using (is_published = true and category = 'course_material');
