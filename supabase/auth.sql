-- GOAE Centro de Datos · autenticación, aprobación y permisos por módulo.
-- Ejecutar en Supabase > SQL Editor después de configurar Auth.
-- IMPORTANTE: primero crea tu cuenta desde la pantalla Solicitar acceso y confirma el correo.
-- Después sustituye el correo de abajo por el tuyo y ejecuta la sección PROMOVER ADMIN.

create table if not exists public.goae_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  role text not null default 'member' check (role in ('admin','member')),
  status text not null default 'pending' check (status in ('pending','approved','rejected','revoked')),
  permissions text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.goae_create_profile()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.goae_profiles(id,email,display_name,role,status,permissions)
  values(new.id,new.email,coalesce(new.raw_user_meta_data->>'display_name',split_part(new.email,'@',1)),'member','pending','{}')
  on conflict (id) do update set email=excluded.email;
  return new;
end; $$;

drop trigger if exists goae_auth_user_created on auth.users;
create trigger goae_auth_user_created after insert on auth.users
for each row execute procedure public.goae_create_profile();

create or replace function public.goae_is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.goae_profiles where id=auth.uid() and role='admin' and status='approved');
$$;
create or replace function public.goae_is_approved()
returns boolean language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.goae_profiles where id=auth.uid() and status='approved');
$$;

alter table public.goae_profiles enable row level security;
drop policy if exists "GOAE profiles read own or admin" on public.goae_profiles;
drop policy if exists "GOAE profiles admin update" on public.goae_profiles;
drop policy if exists "GOAE profiles own read" on public.goae_profiles;
create policy "GOAE profiles read own or admin" on public.goae_profiles
for select to authenticated using (id=auth.uid() or public.goae_is_admin());
create policy "GOAE profiles admin update" on public.goae_profiles
for update to authenticated using (public.goae_is_admin()) with check (public.goae_is_admin());
grant select, update on public.goae_profiles to authenticated;

-- Restringir el estado compartido: ya no se permite acceso anónimo.
alter table public.goae_shared_state enable row level security;
drop policy if exists "GOAE public read shared state" on public.goae_shared_state;
drop policy if exists "GOAE public write shared state" on public.goae_shared_state;
drop policy if exists "GOAE authenticated read approved" on public.goae_shared_state;
drop policy if exists "GOAE authenticated write approved" on public.goae_shared_state;
create policy "GOAE authenticated read approved" on public.goae_shared_state
for select to authenticated using (public.goae_is_approved());
create policy "GOAE authenticated write approved" on public.goae_shared_state
for all to authenticated using (public.goae_is_approved()) with check (public.goae_is_approved());
grant select, insert, update, delete on public.goae_shared_state to authenticated;
revoke all on public.goae_shared_state from anon;

-- PROMOVER ADMIN: ejecutar DESPUÉS de registrarte y confirmar el correo.
-- Cambia el correo por el que usarás como administrador.
-- update public.goae_profiles set role='admin', status='approved', permissions=array['dashboard','projects','tasks','incidents','calendar','reports','archive','team','activity','settings'] where email='TU_CORREO_ADMIN';
