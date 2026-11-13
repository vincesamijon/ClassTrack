-- Instructor Course & Student Manager schema
-- Run this in the Supabase SQL editor.

create extension if not exists pgcrypto;

create table public.subjects (
  id uuid primary key default gen_random_uuid(),
  instructor_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  name text not null check (char_length(trim(name)) between 1 and 120),
  code text check (code is null or char_length(trim(code)) between 1 and 30),
  weekly_schedule jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Run this block separately for databases that already have the subjects table.
alter table public.subjects
  add column if not exists weekly_schedule jsonb not null default '{}'::jsonb;

create sequence public.student_number_seq;

create table public.students (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references public.subjects(id) on delete cascade,
  student_id text not null unique default ('STU-' || lpad(nextval('public.student_number_seq')::text, 6, '0')),
  name text not null check (name ~ '^[A-Za-z]+([ -][A-Za-z]+)*$'),
  age integer not null check (age between 15 and 100),
  address text not null check (char_length(trim(address)) > 0),
  year_level text not null check (year_level in ('1st Year', '2nd Year', '3rd Year', '4th Year')),
  email text not null check (email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'),
  contact_number text not null check (contact_number ~ '^09[0-9]{9}$'),
  created_at timestamptz not null default now()
);

create index students_subject_id_idx on public.students(subject_id);
create index students_name_idx on public.students(name);

create table public.attendance (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references public.subjects(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  attendance_date date not null default current_date,
  marked_at timestamptz not null default now(),
  status text check (status is null or status in ('present', 'absent', 'late')),
  note text,
  unique (subject_id, student_id, attendance_date)
);

create index attendance_subject_date_idx on public.attendance(subject_id, attendance_date desc);

alter table public.subjects enable row level security;
alter table public.students enable row level security;
alter table public.attendance enable row level security;

create policy "instructors manage their subjects"
on public.subjects for all
using (instructor_id = auth.uid())
with check (instructor_id = auth.uid());

create policy "instructors manage students in their subjects"
on public.students for all
using (exists (
  select 1 from public.subjects
  where subjects.id = students.subject_id
    and subjects.instructor_id = auth.uid()
))
with check (exists (
  select 1 from public.subjects
  where subjects.id = students.subject_id
    and subjects.instructor_id = auth.uid()
));

create policy "instructors manage attendance in their subjects"
on public.attendance for all
using (exists (
  select 1 from public.subjects
  where subjects.id = attendance.subject_id
    and subjects.instructor_id = auth.uid()
))
with check (exists (
  select 1 from public.subjects
  where subjects.id = attendance.subject_id
    and subjects.instructor_id = auth.uid()
));
