-- Supabase → SQL Editor → New query → вставить всё → Run
-- ВНИМАНИЕ: старая таблица marks (если была) пересоздаётся, её метки удалятся.

drop table if exists public.marks;

create table public.marks (
  id         bigint generated always as identity primary key,
  title      text not null,              -- название / номер дома
  info       text,                       -- информация о доме
  address    text,                       -- адрес
  lat        double precision not null,
  lng        double precision not null,
  created_at timestamptz not null default now()
);

alter table public.marks enable row level security;

-- Смотреть метки может любой посетитель
create policy "everyone reads" on public.marks
  for select to anon, authenticated using (true);

-- Добавлять и удалять метки может только вошедший администратор
create policy "admin writes" on public.marks
  for all to authenticated using (true) with check (true);

-- Чтобы новые метки появлялись у других посетителей сразу, без перезагрузки
do $$
begin
  alter publication supabase_realtime add table public.marks;
exception when duplicate_object then null;
end $$;
