-- Supabase → SQL Editor → New query → вставить всё → Run
-- Скрипт БЕЗОПАСНЫЙ: ничего не удаляет, метки и легенда сохраняются, можно запускать повторно.
-- Выполняйте файл ЦЕЛИКОМ, до обновления index.html на GitHub.

-- ============ Метки ============
create table if not exists public.marks (
  id            bigint generated always as identity primary key,
  year          int4 not null default 2021,   -- год списка (задаёт цвет и форму)
  title         text,
  info          text,                          -- примечание
  address       text,                          -- место жительства
  workplace     text,                          -- место работы
  birth_date    date,
  cvkk_date     date,
  detection     text,                          -- место и обстоятельства выявления
  clinical_form text,
  phase         text,
  gdu           text,
  bk            text,
  geo_quality   text,                          -- точность адреса: дом / улица / населённый пункт
  color         text not null default '#2a6fd1',
  shape         text not null default 'circle',
  lat           double precision not null,
  lng           double precision not null,
  created_at    timestamptz not null default now()
);

-- Для баз, созданных по прежним версиям
alter table public.marks add column if not exists year          int4 not null default 2021;
alter table public.marks add column if not exists title         text;
alter table public.marks add column if not exists info          text;
alter table public.marks add column if not exists address       text;
alter table public.marks add column if not exists workplace     text;
alter table public.marks add column if not exists birth_date    date;
alter table public.marks add column if not exists cvkk_date     date;
alter table public.marks add column if not exists detection     text;
alter table public.marks add column if not exists clinical_form text;
alter table public.marks add column if not exists phase         text;
alter table public.marks add column if not exists gdu           text;
alter table public.marks add column if not exists bk            text;
alter table public.marks add column if not exists geo_quality   text;
alter table public.marks add column if not exists color text not null default '#2a6fd1';
alter table public.marks add column if not exists shape text not null default 'circle';

alter table public.marks enable row level security;

grant usage on schema public to anon, authenticated;
grant select on public.marks to anon;
grant select, insert, update, delete on public.marks to authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;

-- Метки (без ФИО) видны всем посетителям сайта
drop policy if exists "everyone reads" on public.marks;
create policy "everyone reads" on public.marks
  for select to anon, authenticated using (true);

-- Добавлять, менять и удалять метки может только вошедший сотрудник
drop policy if exists "admin writes" on public.marks;
create policy "admin writes" on public.marks
  for all to authenticated using (true) with check (true);

-- Новые метки появляются у других посетителей без перезагрузки
do $$
begin
  alter publication supabase_realtime add table public.marks;
exception when duplicate_object then null;
end $$;

-- ============ ФИО: отдельная таблица, ТОЛЬКО для сотрудников ============
-- Посетители без входа не могут прочитать эту таблицу ни при каких запросах:
-- у роли anon нет к ней никаких прав.
create table if not exists public.marks_private (
  mark_id bigint primary key references public.marks(id) on delete cascade,
  fio     text
);

alter table public.marks_private enable row level security;

revoke all on public.marks_private from anon;
revoke all on public.marks_private from public;
grant select, insert, update, delete on public.marks_private to authenticated;

drop policy if exists "staff only" on public.marks_private;
create policy "staff only" on public.marks_private
  for all to authenticated using (true) with check (true);

-- Всем уже существующим меткам вместо имён ставится "ФИО"
insert into public.marks_private (mark_id, fio)
select id, 'ФИО' from public.marks
on conflict (mark_id) do nothing;

-- ============ Легенда по годам ============
create table if not exists public.legend (
  year       int4 primary key,
  color      text not null,
  shape      text not null,
  label      text not null,
  updated_at timestamptz not null default now()
);

alter table public.legend enable row level security;
grant select on public.legend to anon, authenticated;
grant insert, update on public.legend to authenticated;

drop policy if exists "legend reads" on public.legend;
create policy "legend reads" on public.legend
  for select to anon, authenticated using (true);

drop policy if exists "legend writes" on public.legend;
create policy "legend writes" on public.legend
  for all to authenticated using (true) with check (true);

insert into public.legend (year, color, shape, label) values
  (2021, '#2a6fd1', 'circle',   'Данные 2021 года'),
  (2022, '#2f7d4f', 'square',   'Данные 2022 года'),
  (2023, '#e67e00', 'triangle', 'Данные 2023 года'),
  (2024, '#d0021b', 'diamond',  'Данные 2024 года'),
  (2025, '#7b3fb3', 'pin',      'Данные 2025 года'),
  (2026, '#0ea5e9', 'hexagon',  'Данные 2026 года')
on conflict (year) do nothing;

-- ============ По желанию: закрыть метки и от посетителей без входа ============
-- В метках остаются адрес, дата рождения и диагноз. Чтобы их видели только сотрудники,
-- снимите комментарии с трёх строк ниже и выполните их.
-- drop policy if exists "everyone reads" on public.marks;
-- create policy "staff reads" on public.marks for select to authenticated using (true);
-- revoke select on public.marks from anon;