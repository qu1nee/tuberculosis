-- Выполните этот скрипт в Supabase: SQL Editor → New query → Run

create table if not exists public.marks (
  id          bigint generated always as identity primary key,
  title       text        not null check (char_length(title) between 1 and 120),
  note        text        check (char_length(note) <= 2000),
  category    text        not null default 'other',
  address     text,
  lat         double precision not null check (lat between 55 and 59),
  lng         double precision not null check (lng between 50 and 55),
  created_at  timestamptz not null default now()
);

create index if not exists marks_geo_idx on public.marks (lat, lng);

-- Защита на уровне строк (RLS)
alter table public.marks enable row level security;

-- Читать метки может любой посетитель сайта
drop policy if exists "marks_read" on public.marks;
create policy "marks_read" on public.marks
  for select to anon using (true);

-- Добавлять метки может любой посетитель сайта
drop policy if exists "marks_insert" on public.marks;
create policy "marks_insert" on public.marks
  for insert to anon with check (true);

-- Удаление по умолчанию ЗАПРЕЩЕНО.
-- Если нужно, чтобы посетители могли удалять метки, раскомментируйте
-- политику ниже и поставьте ALLOW_DELETE = true в index.html.
-- Внимание: тогда любой сможет удалить любую метку.
--
-- drop policy if exists "marks_delete" on public.marks;
-- create policy "marks_delete" on public.marks
--   for delete to anon using (true);
