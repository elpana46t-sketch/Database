# GOAE · Centro de Datos

Aplicación web institucional con interfaz verde original, almacenamiento compartido Supabase, acceso mediante cuentas y aprobación administrativa.

## 1. Configuración inicial

1. Publica esta carpeta en Vercel o en tu alojamiento estático.
2. En Supabase, habilita **Authentication → Providers → Email**.
3. En Authentication → URL Configuration, configura la URL de tu web como Site URL y añade sus variantes de vista previa a Redirect URLs si las utilizas.
4. Abre `config.js` y sustituye `SUPABASE_URL` y `SUPABASE_ANON_KEY` por la URL del proyecto y su clave pública (anon/publishable). Nunca pongas aquí `service_role` o una clave secreta.
5. En Supabase → SQL Editor, ejecuta primero `supabase/shared_storage.sql` si la tabla compartida aún no existe.
6. Ejecuta después `supabase/auth.sql`. Este segundo script retira las políticas anónimas y limita los datos a usuarios autenticados y aprobados.
7. Ejecuta `supabase/media_storage.sql` para crear el bucket privado `goae-media` y sus permisos. Este paso es necesario para subir y consultar imágenes y documentos.

## 2. Crear el primer administrador

1. Abre la web y pulsa **Solicitar acceso** con el correo que será administrador y una contraseña de al menos 8 caracteres.
2. Si Supabase tiene confirmación de correo activada, confirma el mensaje recibido.
3. En Supabase → SQL Editor, ejecuta esta instrucción sustituyendo el correo:

```sql
update public.goae_profiles
set role='admin', status='approved',
    permissions=array['dashboard','projects','tasks','incidents','calendar','reports','archive','team','activity','settings']
where email='TU_CORREO_ADMIN';
```

4. Inicia sesión en la web. Aparecerá **Administración de accesos** en el menú lateral.

## 3. Alta y permisos de integrantes

- Cada integrante pulsa **Solicitar acceso**, introduce correo y contraseña y, si corresponde, confirma su correo.
- La cuenta queda en estado **pending** y no puede consultar datos mientras no sea aprobada.
- Administración abre **Administración de accesos** y puede aprobar o rechazar solicitudes.
- Para usuarios aprobados puede marcar o desmarcar los módulos autorizados y guardar los permisos.
- También puede revocar el acceso. El usuario revocado deja de poder leer o modificar los datos compartidos.
- Los cambios de permisos se aplican al volver a iniciar sesión o al refrescar la sesión.

## 4. Seguridad y funcionamiento

- La aplicación no usa pantalla de acceso local simulada: el inicio de sesión lo gestiona Supabase Auth.
- Las políticas RLS de `auth.sql` bloquean el acceso anónimo a la tabla compartida.
- No compartas la clave `service_role`. Solo utiliza la clave pública de cliente en `config.js`.
- La aprobación controla el acceso a la base de datos. Los permisos de módulos controlan además la navegación de la interfaz.
- Para una instalación institucional con datos sensibles, activa confirmación de correo y políticas de contraseña robustas. Considera MFA y copias de seguridad.

## Archivos

- `index.html`, `styles.css`, `local.css`: interfaz original.
- `emblema-goae.png`: emblema original.
- `app.js`: módulos y operaciones.
- `auth.js`: login, registro de solicitudes, aprobación y permisos.
- `config.js`: URL y clave pública de Supabase.
- `supabase/shared_storage.sql`: tabla de estado compartido y Realtime.
- `supabase/auth.sql`: perfiles, aprobación, roles y políticas RLS.
- `supabase/media_storage.sql`: bucket privado de imágenes/documentos, límite de 25 MB y permisos de lectura para integrantes aprobados y gestión de archivos solo para administradores.

## 5. Archivo documental multimedia

- Administración puede subir imágenes JPG, PNG y WEBP, además de PDF y documentos Office/texto admitidos, hasta 25 MB por archivo.
- Los archivos se guardan en el bucket privado `goae-media`; no se convierten a Base64 ni se guardan dentro del registro JSON compartido.
- Los registros compartidos conservan el nombre, categoría, descripción, proyecto asociado y ruta del objeto.
- Los integrantes aprobados pueden consultar/descargar mediante enlaces temporales firmados. Administración puede añadir, sustituir y eliminar archivos.
- Los documentos antiguos basados en enlaces externos se mantienen compatibles.
- Los informes generales incorporan las fotografías registradas y los informes de proyecto incorporan las fotografías asociadas a ese proyecto. Los PDF se obtienen mediante Imprimir → Guardar como PDF.

**Importante:** después de desplegar esta versión, ejecuta `supabase/media_storage.sql` en el mismo proyecto Supabase. Si no ejecutas este script, la interfaz seguirá cargando, pero la subida privada no estará disponible. No se requiere borrar ni recrear los datos existentes.
