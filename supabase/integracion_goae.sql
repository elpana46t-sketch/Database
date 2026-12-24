-- GOAE INTEGRADO · Migración común para Centro de Datos + Centro de Mando
-- Ejecutar sobre el proyecto Supabase ACTUAL de GOAE, cuyo esquema base ya existe.
-- Conserva goae_profiles del Centro de Datos (email, display_name, role, status, permissions).
-- No crea un segundo sistema de verificación ni modifica el procedimiento de aprobación.

create extension if not exists pgcrypto;

-- Mapas y datos del Centro de Mando
create table if not exists public.goae_maps (
  id text primary key,
  name text not null default 'Mapa',
  data jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id) on delete set null,
  revision integer not null default 1
);
ALTER TABLE public.goae_maps ADD COLUMN IF NOT EXISTS revision integer NOT NULL DEFAULT 1;
alter table public.goae_maps enable row level security;
drop policy if exists "GOAE maps read approved" on public.goae_maps;
drop policy if exists "GOAE maps insert approved" on public.goae_maps;
drop policy if exists "GOAE maps update approved" on public.goae_maps;
drop policy if exists "GOAE maps delete approved" on public.goae_maps;
create policy "GOAE maps read approved" on public.goae_maps for select to authenticated using (public.goae_is_approved());
create policy "GOAE maps insert approved" on public.goae_maps for insert to authenticated with check (public.goae_is_approved() and updated_by=auth.uid());
create policy "GOAE maps update approved" on public.goae_maps for update to authenticated using (public.goae_is_approved()) with check (public.goae_is_approved() and updated_by=auth.uid());
create policy "GOAE maps delete approved" on public.goae_maps for delete to authenticated using (public.goae_is_approved());
grant select,insert,update,delete on public.goae_maps to authenticated;
alter table public.goae_maps replica identity full;

-- Auditoría central de cambios (no sustituye el historial funcional de cada módulo)
create table if not exists public.goae_audit_log (
  id bigserial primary key,
  table_name text not null,
  record_key text,
  operation text not null,
  actor uuid references auth.users(id) on delete set null,
  changed_at timestamptz not null default now(),
  before_data jsonb,
  after_data jsonb
);
alter table public.goae_audit_log enable row level security;
drop policy if exists "GOAE audit admin read" on public.goae_audit_log;
create policy "GOAE audit admin read" on public.goae_audit_log for select to authenticated using (public.goae_is_admin());
grant select on public.goae_audit_log to authenticated;

create or replace function public.goae_audit_row()
returns trigger language plpgsql security definer set search_path=public as $$
declare oldj jsonb; newj jsonb; k text;
begin
  if tg_op='INSERT' then oldj:=null; newj:=to_jsonb(new);
  elsif tg_op='UPDATE' then oldj:=to_jsonb(old); newj:=to_jsonb(new);
  else oldj:=to_jsonb(old); newj:=null; end if;
  k:=coalesce(newj->>'id',oldj->>'id','1');
  insert into public.goae_audit_log(table_name,record_key,operation,actor,before_data,after_data)
  values(tg_table_name,k,tg_op,auth.uid(),oldj,newj);
  if tg_op='DELETE' then return old; else return new; end if;
end; $$;
drop trigger if exists goae_audit_maps on public.goae_maps;
create trigger goae_audit_maps after insert or update or delete on public.goae_maps for each row execute function public.goae_audit_row();
drop trigger if exists goae_audit_shared_state on public.goae_shared_state;
create trigger goae_audit_shared_state after insert or update or delete on public.goae_shared_state for each row execute function public.goae_audit_row();

-- Notificaciones dirigidas a usuarios. La aplicación puede generarlas por evento.
create table if not exists public.goae_notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  body text not null default '',
  category text not null default 'general',
  target text,
  created_at timestamptz not null default now(),
  read_at timestamptz
);
alter table public.goae_notifications enable row level security;
drop policy if exists "GOAE notifications own read" on public.goae_notifications;
drop policy if exists "GOAE notifications own update" on public.goae_notifications;
drop policy if exists "GOAE notifications admin insert" on public.goae_notifications;
create policy "GOAE notifications own read" on public.goae_notifications for select to authenticated using (user_id=auth.uid() and public.goae_is_approved());
create policy "GOAE notifications own update" on public.goae_notifications for update to authenticated using (user_id=auth.uid() and public.goae_is_approved()) with check (user_id=auth.uid() and public.goae_is_approved());
create policy "GOAE notifications admin insert" on public.goae_notifications for insert to authenticated with check (public.goae_is_admin());
grant select,update,insert on public.goae_notifications to authenticated;

-- Presencia/última actividad. La presencia es orientativa; no equivale a garantía de sesión activa.
create table if not exists public.goae_presence (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  module text,
  last_seen timestamptz not null default now()
);
alter table public.goae_presence enable row level security;
drop policy if exists "GOAE presence approved read" on public.goae_presence;
drop policy if exists "GOAE presence own write" on public.goae_presence;
create policy "GOAE presence approved read" on public.goae_presence for select to authenticated using (public.goae_is_approved());
create policy "GOAE presence own write" on public.goae_presence for all to authenticated using (user_id=auth.uid() and public.goae_is_approved()) with check (user_id=auth.uid() and public.goae_is_approved());
grant select,insert,update,delete on public.goae_presence to authenticated;

-- Instantáneas manuales para recuperación lógica. Para backups automáticos completos,
-- activar además backups/PITR en Supabase: este snapshot NO sustituye un backup físico.
create table if not exists public.goae_snapshots (
  id uuid primary key default gen_random_uuid(),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  label text not null default 'Copia manual',
  shared_state jsonb,
  maps jsonb
);
alter table public.goae_snapshots enable row level security;
drop policy if exists "GOAE snapshots admin all" on public.goae_snapshots;
create policy "GOAE snapshots admin all" on public.goae_snapshots for all to authenticated using (public.goae_is_admin()) with check (public.goae_is_admin());
grant select,insert,update,delete on public.goae_snapshots to authenticated;
create or replace function public.goae_create_snapshot(p_label text default 'Copia manual')
returns uuid language plpgsql security definer set search_path=public as $$
declare sid uuid;
begin
 if not public.goae_is_admin() then raise exception 'Solo administración puede crear copias'; end if;
 insert into public.goae_snapshots(created_by,label,shared_state,maps)
 select auth.uid(),coalesce(nullif(p_label,''),'Copia manual'),
   (select payload from public.goae_shared_state where id=1),
   coalesce((select jsonb_agg(jsonb_build_object('id',id,'name',name,'data',data,'updated_at',updated_at)) from public.goae_maps),'[]'::jsonb)
 returning id into sid;
 return sid;
end; $$;
grant execute on function public.goae_create_snapshot(text) to authenticated;

-- Buscador global básico sobre nombres/títulos presentes en estado compartido y mapas.
create or replace function public.goae_global_search(q text)
returns table(source text, record_id text, title text, excerpt text)
language plpgsql stable security definer set search_path=public as $$
begin
 if not public.goae_is_approved() then raise exception 'Acceso no autorizado'; end if;
 if length(trim(coalesce(q,'')))<2 then return; end if;
 return query
 select 'mapa',m.id,m.name,left(coalesce(m.data->>'officer','')||' · '||coalesce(m.data->>'game',''),180)
 from public.goae_maps m where m.name ilike '%'||q||'%' or m.data::text ilike '%'||q||'%'
 union all
 select 'centro_datos',x.key,x.title,left(x.body,180)
 from public.goae_shared_state s
 cross join lateral (select 'proyecto'::text as key, coalesce(v->>'name',v->>'title','Proyecto') as title, coalesce(v::text,'') as body from jsonb_array_elements(coalesce(s.payload->'projects','[]'::jsonb)) v
 union all select 'tarea',coalesce(v->>'id',''),coalesce(v->>'title','Tarea'),v::text from jsonb_array_elements(coalesce(s.payload->'tasks','[]'::jsonb)) v
 union all select 'incidencia',coalesce(v->>'id',''),coalesce(v->>'title','Incidencia'),v::text from jsonb_array_elements(coalesce(s.payload->'incidents','[]'::jsonb)) v) x
 where x.title ilike '%'||q||'%' or x.body ilike '%'||q||'%'
 limit 100;
end; $$;
grant execute on function public.goae_global_search(text) to authenticated;

-- Activar Realtime para tablas colaborativas
DO $$ DECLARE t text; BEGIN
 FOREACH t IN ARRAY ARRAY['goae_maps','goae_audit_log','goae_notifications','goae_presence'] LOOP
  IF NOT EXISTS(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename=t) THEN
   EXECUTE format('alter publication supabase_realtime add table public.%I',t);
  END IF;
 END LOOP;
END $$;
