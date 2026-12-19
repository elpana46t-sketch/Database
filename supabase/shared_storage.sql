-- GOAE Centro de Datos: almacenamiento compartido sin inicio de sesión.
-- Ejecutar UNA SOLA VEZ en Supabase > SQL Editor.
-- AVISO: sin login, cualquier persona que conozca la URL pública de la app y su clave
-- publicable puede leer, modificar o borrar el estado completo. No guardar datos sensibles.

create table if not exists public.goae_shared_state (
  id integer primary key check (id = 1),
  payload jsonb not null default '{"projects":[],"tasks":[],"incidents":[],"activity":[]}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.goae_shared_state enable row level security;
drop policy if exists "GOAE public read shared state" on public.goae_shared_state;
drop policy if exists "GOAE public write shared state" on public.goae_shared_state;
create policy "GOAE public read shared state" on public.goae_shared_state
  for select to anon, authenticated using (true);
create policy "GOAE public write shared state" on public.goae_shared_state
  for all to anon, authenticated using (true) with check (true);

grant select, insert, update, delete on public.goae_shared_state to anon, authenticated;

do $$ begin
  alter publication supabase_realtime add table public.goae_shared_state;
exception when duplicate_object then null; when undefined_object then null; end $$;

insert into public.goae_shared_state(id,payload)
values (1, '{"projects":[],"tasks":[],"incidents":[],"activity":[]}'::jsonb)
on conflict (id) do nothing;
