-- AQA Phase 11: books, monthly fee generation, account deletion.
-- Run AFTER phase3_schema.sql and phase4_schema.sql.

-- Delete my own account (required by Play Store). Admin accounts are protected.
create or replace function public.delete_my_account() returns void
language plpgsql security definer set search_path = public, auth as $$
begin
  if auth.uid() is null then raise exception 'Not logged in'; end if;
  if exists (select 1 from public.profiles where id = auth.uid() and role = 'admin') then
    raise exception 'Admin accounts cannot be deleted from the app';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- Monthly fee per batch, and one-tap generation of this month's fee records.
alter table public.academy_batches add column if not exists monthly_fee numeric(12,2) not null default 0
  check (monthly_fee >= 0);
alter table public.fee_records add column if not exists batch_id bigint
  references public.academy_batches(id) on delete set null;

create or replace function public.generate_monthly_fees(p_month date default date_trunc('month', current_date)::date)
returns int language plpgsql security definer set search_path = public as $$
declare n int;
begin
  if not public.is_admin() then raise exception 'Only admin can generate fees'; end if;
  insert into public.fee_records (student_id, period, description, amount_due, batch_id)
  select bs.student_id, date_trunc('month', p_month)::date, 'Monthly fee - ' || b.name, b.monthly_fee, b.id
  from public.batch_students bs
  join public.academy_batches b on b.id = bs.batch_id
  join public.academy_students s on s.id = bs.student_id
  where b.monthly_fee > 0 and lower(s.status) <> 'inactive'
    and not exists (
      select 1 from public.fee_records f
      where f.student_id = bs.student_id and f.batch_id = b.id
        and f.period = date_trunc('month', p_month)::date);
  get diagnostics n = row_count;
  return n;
end;
$$;

-- The four tajweed books (upload the PDFs to the bucket folder "books/").
insert into public.academy_materials (title, category, storage_path, description, sort_order, is_published) values
  ('Jami-ul-Waqf ma Marifat-ul-Wuquf', 'course_material', 'books/jamiul-waqf.pdf', 'جامع الوقف مع معرفۃ الوقوف', 10, true),
  ('Marifat-ut-Tajweed ma Jami-ut-Tajweed', 'course_material', 'books/marifatut-tajweed.pdf', 'معرفۃ التجوید مع جامع التجوید', 20, true),
  ('Ziya-ul-Qira''at', 'course_material', 'books/ziyaul-qiraat.pdf', 'ضیاء القراءات', 30, true),
  ('Fawaid Makkiyya ma Marifat-ur-Rusum', 'course_material', 'books/fawaid-makkiya.pdf', 'فوائد مکیہ مع معرفۃ الرسوم', 40, true)
on conflict (storage_path) do nothing;
