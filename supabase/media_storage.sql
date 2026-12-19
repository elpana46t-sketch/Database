-- GOAE Centro de Datos · almacenamiento privado de fotografías y documentos.
-- Ejecutar DESPUÉS de auth.sql. No modifica ni elimina tablas o registros existentes.
-- Bucket privado: la aplicación genera enlaces temporales firmados para consulta.

insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values (
  'goae-media',
  'goae-media',
  false,
  26214400,
  array[
    'image/jpeg','image/png','image/webp','application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'application/vnd.ms-powerpoint',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'text/plain'
  ]
)
on conflict (id) do update set
  public = false,
  file_size_limit = 26214400,
  allowed_mime_types = excluded.allowed_mime_types;

-- Eliminar únicamente políticas previas con estos nombres para permitir reejecutar el script.
drop policy if exists "GOAE media approved read" on storage.objects;
drop policy if exists "GOAE media admin upload" on storage.objects;
drop policy if exists "GOAE media admin update" on storage.objects;
drop policy if exists "GOAE media admin delete" on storage.objects;

create policy "GOAE media approved read"
on storage.objects for select to authenticated
using (bucket_id = 'goae-media' and public.goae_is_approved());

create policy "GOAE media admin upload"
on storage.objects for insert to authenticated
with check (bucket_id = 'goae-media' and public.goae_is_admin());

create policy "GOAE media admin update"
on storage.objects for update to authenticated
using (bucket_id = 'goae-media' and public.goae_is_admin())
with check (bucket_id = 'goae-media' and public.goae_is_admin());

create policy "GOAE media admin delete"
on storage.objects for delete to authenticated
using (bucket_id = 'goae-media' and public.goae_is_admin());
