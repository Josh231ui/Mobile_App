-- ============================================================
--  AccelLab access hardening
--  Paste this WHOLE file into: Supabase Dashboard > SQL Editor
--  and press Run. Safe to run more than once.
--
--  What it changes:
--   * teachers can only read their own classes
--   * students join a class through a SECURITY DEFINER function
--     instead of reading the classes table
--   * students fetch their class's teacher-made challenges through
--     a function instead of a public challenge read
--   * class rosters and scores are readable only by the class teacher
--
--  Run it AFTER the app build that calls join_class() and
--  challenges_for_code() is installed (older builds keep working:
--  they simply fall back to the old direct queries until then).
-- ============================================================

-- ---------- helper: does the signed-in teacher own this class? ----------
create or replace function public.is_class_teacher(p_class_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.classes c
    where c.id = p_class_id and c.teacher_id = auth.uid()
  );
$$;

revoke all on function public.is_class_teacher(uuid) from public;
grant execute on function public.is_class_teacher(uuid) to anon, authenticated;

-- ---------- classes: only the owning teacher reads them ----------
drop policy if exists "anyone can read classes" on public.classes;
drop policy if exists "teacher reads own classes" on public.classes;
create policy "teacher reads own classes" on public.classes
  for select using (auth.uid() = teacher_id);

-- ---------- students join with a class code ----------
-- Re-uses an existing student row with the same name (case-insensitive)
-- so scores/history stay linked to one student.
create or replace function public.join_class(p_code text, p_name text)
returns table (
  class_id uuid,
  class_code text,
  class_name text,
  student_id uuid,
  student_name text
)
language plpgsql
security definer
set search_path = public
as $$
declare
  cls public.classes;
  sid uuid;
  clean text := trim(coalesce(p_name, ''));
begin
  if clean = '' then
    return;
  end if;

  select * into cls
  from public.classes
  where code = upper(trim(coalesce(p_code, '')))
  limit 1;

  if cls.id is null then
    return; -- unknown code: no rows
  end if;

  select s.id into sid
  from public.students s
  where s.class_id = cls.id and lower(s.name) = lower(clean)
  limit 1;

  if sid is null then
    begin
      insert into public.students (class_id, name)
      values (cls.id, clean)
      returning id into sid;
    exception when unique_violation then
      -- Another device joined with the same name at the same moment.
      select s.id into sid
      from public.students s
      where s.class_id = cls.id and lower(s.name) = lower(clean)
      limit 1;
    end;
  end if;

  return query select cls.id, cls.code, cls.name, sid, clean;
end;
$$;

revoke all on function public.join_class(text, text) from public;
grant execute on function public.join_class(text, text) to anon, authenticated;

-- ---------- challenges for a class code (students play them) ----------
create or replace function public.challenges_for_code(p_code text, p_session int)
returns setof public.challenges
language sql
stable
security definer
set search_path = public
as $$
  select ch.*
  from public.challenges ch
  join public.classes c on c.id = ch.class_id
  where c.code = upper(trim(coalesce(p_code, '')))
    and ch.session_id = p_session
  order by ch.created_at;
$$;

revoke all on function public.challenges_for_code(text, int) from public;
grant execute on function public.challenges_for_code(text, int) to anon, authenticated;

-- ---------- students: roster readable by the class teacher only ----------
drop policy if exists "anyone can read students" on public.students;
drop policy if exists "class teacher reads students" on public.students;
create policy "class teacher reads students" on public.students
  for select using (public.is_class_teacher(class_id));

-- Joining now happens inside join_class(); close the open insert.
drop policy if exists "anyone can join a class" on public.students;

-- ---------- scores: readable by the class teacher only ----------
-- Students still insert their own score rows (no student sign-in yet,
-- so the student id acts as the bearer token).
drop policy if exists "anyone can read scores" on public.scores;
drop policy if exists "class teacher reads scores" on public.scores;
create policy "class teacher reads scores" on public.scores
  for select using (
    exists (
      select 1 from public.students s
      where s.id = scores.student_id
        and public.is_class_teacher(s.class_id)
    )
  );

-- reportScore() upserts, so a replayed attempt needs UPDATE as well.
-- (As open as the insert policy: a student id is the bearer token.)
drop policy if exists "anyone updates scores" on public.scores;
create policy "anyone updates scores" on public.scores
  for update using (true) with check (true);

-- ---------- challenges: readable by the class teacher only ----------
-- Students read them through challenges_for_code().
drop policy if exists "anyone can read challenges" on public.challenges;
drop policy if exists "class teacher reads challenges" on public.challenges;
create policy "class teacher reads challenges" on public.challenges
  for select using (public.is_class_teacher(class_id));
