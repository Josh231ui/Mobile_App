-- ============================================================
--  AccelLab teacher profiles
--  Paste this WHOLE file into: Supabase Dashboard > SQL Editor
--  and press Run. Safe to run more than once.
--
--  Supabase keeps teacher sign-ins in auth.users — a protected schema
--  the Table Editor does not list. This creates one normal
--  public.teachers row per account, so teachers show up in the Table
--  Editor and you can add your own columns (school, section, role…).
--
--  Run order: supabase_schema.sql -> supabase_hardening.sql -> this.
-- ============================================================

-- ---------- mirror table ----------
create table if not exists public.teachers (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  name text,
  created_at timestamptz not null default now()
);

alter table public.teachers enable row level security;

-- A teacher sees and edits only their own row. Inserts/deletes are left to
-- the trigger and the auth.users cascade, so there is no client insert policy.
drop policy if exists "teacher reads own row" on public.teachers;
create policy "teacher reads own row" on public.teachers
  for select using (auth.uid() = id);

drop policy if exists "teacher updates own row" on public.teachers;
create policy "teacher updates own row" on public.teachers
  for update using (auth.uid() = id) with check (auth.uid() = id);

-- Belt and braces: Supabase normally grants these by default for new public
-- tables; RLS above still limits every row to its owner.
grant select, update on public.teachers to authenticated;

-- ---------- keep auth.users -> public.teachers in sync ----------
create or replace function public.sync_teacher_row()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.teachers (id, email, name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'name', '')
  )
  on conflict (id) do update
    set email = excluded.email,
        name = excluded.name;
  return new;
end;
$$;

-- New teacher sign-ups.
drop trigger if exists on_auth_teacher_created on auth.users;
create trigger on_auth_teacher_created
  after insert on auth.users
  for each row execute function public.sync_teacher_row();

-- Name / email changes (last_sign_in_at updates are ignored on purpose).
drop trigger if exists on_auth_teacher_updated on auth.users;
create trigger on_auth_teacher_updated
  after update of email, raw_user_meta_data on auth.users
  for each row execute function public.sync_teacher_row();

-- ---------- backfill accounts that already exist ----------
-- do nothing on conflict: a teacher may have edited `name` in this table.
insert into public.teachers (id, email, name)
select id, email, coalesce(raw_user_meta_data->>'name', '')
from auth.users
on conflict (id) do nothing;

-- ---------- checks ----------
-- select * from public.teachers order by created_at;
-- select c.name as class, c.code, t.email as owner
--   from public.classes c
--   left join public.teachers t on t.id = c.teacher_id
--   order by c.created_at;
