-- ============================================================
--  AccelLab online database
--  Paste this WHOLE file into: Supabase Dashboard > SQL Editor
--  and press Run. Safe to run more than once.
--
--  Then run supabase_hardening.sql once: it removes the public read
--  policies below so a teacher only sees their own classes.
--  Optionally run supabase_teachers.sql for a public.teachers profile
--  table (a mirror of auth.users, visible in the Table Editor).
-- ============================================================

-- ---------- classes ----------
create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  name text not null,
  teacher_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

-- ---------- students ----------
create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now(),
  unique (class_id, name)
);

-- ---------- scores ----------
-- kind: 'lesson' | 'challenge' | 'teacher_challenge'
create table if not exists public.scores (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete cascade,
  session_id smallint not null,
  kind text not null,
  label text not null,
  score smallint not null,
  max_score smallint not null,
  created_at timestamptz not null default now(),
  unique (student_id, session_id, kind, label)
);

-- ---------- teacher-made challenges ----------
create table if not exists public.challenges (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes(id) on delete cascade,
  session_id smallint not null check (session_id between 1 and 8),
  title text not null,
  prompt text not null,
  choices jsonb not null,
  answer int not null,
  explanation text,
  created_at timestamptz not null default now()
);

-- ---------- row level security ----------
alter table public.classes enable row level security;
alter table public.students enable row level security;
alter table public.scores enable row level security;
alter table public.challenges enable row level security;

-- classes: the teacher owns them
create policy "teacher manages own classes" on public.classes
  for all using (auth.uid() = teacher_id)
  with check (auth.uid() = teacher_id);
create policy "anyone can read classes" on public.classes
  for select using (true);

-- students: anyone can read; anyone can join (join-code info lives in app)
create policy "anyone can read students" on public.students
  for select using (true);
create policy "anyone can join a class" on public.students
  for insert with check (true);
create policy "class teacher manages students" on public.students
  for delete using (
    exists (
      select 1 from public.classes c
      where c.id = class_id and c.teacher_id = auth.uid()
    )
  );

-- scores: anyone can read (dashboard), anyone inserts (students)
create policy "anyone can read scores" on public.scores
  for select using (true);
create policy "anyone can record scores" on public.scores
  for insert with check (true);
-- reportScore() upserts, so replaying an attempt needs UPDATE too.
create policy "anyone updates scores" on public.scores
  for update using (true) with check (true);
create policy "class teacher manages scores" on public.scores
  for delete using (
    exists (
      select 1 from public.students s
      join public.classes c on c.id = s.class_id
      where s.id = scores.student_id and c.teacher_id = auth.uid()
    )
  );

-- challenges: anyone can read (students play them); teacher owns writes
create policy "anyone can read challenges" on public.challenges
  for select using (true);
create policy "class teacher manages challenges" on public.challenges
  for all using (
    exists (
      select 1 from public.classes c
      where c.id = class_id and c.teacher_id = auth.uid()
    )
  ) with check (
    exists (
      select 1 from public.classes c
      where c.id = class_id and c.teacher_id = auth.uid()
    )
  );
