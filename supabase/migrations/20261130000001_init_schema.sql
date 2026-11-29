-- Karamogo V1 schema: public lesson content, private child data reachable only through RPC functions.

create table public.centres (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  city text,
  created_at timestamptz not null default now()
);

create table public.lessons (
  id uuid primary key default gen_random_uuid(),
  subject text not null check (subject in ('lecture','calcul')),
  level int not null check (level >= 1),
  sort_order int not null,
  title_fr text not null,
  title_mos text,
  intro_fr text not null,
  intro_mos text,
  audio_intro_fr text,
  audio_intro_mos text,
  emoji text,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  unique (subject, sort_order)
);

create table public.exercises (
  id uuid primary key default gen_random_uuid(),
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  sort_order int not null,
  kind text not null check (kind in ('choose_letter','choose_syllable','choose_number','count_objects','choose_word')),
  prompt_fr text not null,
  prompt_mos text,
  audio_prompt_fr text,
  audio_prompt_mos text,
  display text,
  options jsonb not null,
  answer text not null,
  created_at timestamptz not null default now(),
  unique (lesson_id, sort_order)
);

create table public.children (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^[0-9]{4}$'),
  secret uuid not null default gen_random_uuid(),
  language text not null default 'fr' check (language in ('fr','mos','dyu')),
  age_band text check (age_band in ('6-8','9-12','13-15')),
  centre_id uuid references public.centres(id),
  created_at timestamptz not null default now()
);

create table public.attempts (
  id bigint generated always as identity primary key,
  child_id uuid not null references public.children(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete cascade,
  given_answer text not null,
  is_correct boolean not null,
  answered_at timestamptz not null default now()
);

create table public.lesson_progress (
  child_id uuid not null references public.children(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  best_score int not null default 0,
  stars int not null default 0 check (stars between 0 and 3),
  completions int not null default 0,
  last_played_at timestamptz not null default now(),
  primary key (child_id, lesson_id)
);

create index on public.exercises (lesson_id);
create index on public.attempts (child_id);
create index on public.attempts (exercise_id);
create index on public.children (centre_id);
create index on public.lesson_progress (lesson_id);

alter table public.centres enable row level security;
alter table public.lessons enable row level security;
alter table public.exercises enable row level security;
alter table public.children enable row level security;
alter table public.attempts enable row level security;
alter table public.lesson_progress enable row level security;

-- Lesson content is public (open educational content).
create policy "Published lessons are readable" on public.lessons
  for select to anon, authenticated using (is_published);
create policy "Exercises of published lessons are readable" on public.exercises
  for select to anon, authenticated
  using (exists (select 1 from public.lessons l where l.id = lesson_id and l.is_published));
create policy "Centres are readable" on public.centres
  for select to anon, authenticated using (true);
-- children, attempts, lesson_progress: no policies => only reachable through the functions below.
