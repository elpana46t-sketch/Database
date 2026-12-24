# GOAE · Plataforma integrada — Centro de Datos + Centro de Mando

Esta versión continúa las estructuras originales del Centro de Datos y del Centro de Mando. El Centro de Datos sigue siendo la aplicación principal; Centro de Mando se integra como módulo cartográfico dentro de su navegación.

## Qué conserva

- El diseño institucional, emblema y módulos del Centro de Datos.
- El acceso institucional existente mediante Supabase Auth y `goae_profiles`, incluido el procedimiento actual de aprobación y revocación.
- Los perfiles, cuentas y permisos existentes; el proyecto no crea usuarios ni cambia estados automáticamente.
- Los datos ya guardados en `goae_shared_state`.
- Las funciones cartográficas del Centro de Mando: mapas, terreno, capas/fondo, unidades, rutas, zonas, marcadores, órdenes, acontecimientos, personal, versiones, auditoría, exportación e importación y plantillas.
- Los mapas compartidos en `goae_maps` si ya existían; la migración añade la columna `revision` sin borrar filas.

## Instalación prevista (una única migración SQL como máximo)

**Antes de publicar:** descarga una copia de seguridad desde Supabase (Database backups) y conserva el ZIP anterior. No ejecutes `schema.sql`, `auth.sql` ni `shared_storage.sql` sobre la base existente: tu base ya tiene esas tablas, funciones y políticas.

1. Abre `config.js` y coloca la Project URL y la clave pública `anon`/`publishable` del mismo proyecto Supabase que utiliza actualmente GOAE. No uses `service_role`.
2. En Supabase SQL Editor, ejecuta una sola vez `supabase/integracion_goae.sql`. Es una migración aditiva: crea las tablas auxiliares/cartográficas que falten, habilita RLS y Realtime y añade `revision` a `goae_maps`. No elimina ni reinicia las tablas existentes ni modifica los cuatro perfiles conocidos.
3. Publica el contenido de esta carpeta en el repositorio GitHub que ya despliega el Centro de Datos. Mantén la configuración de Vercel actual.
4. Abre la web y entra con tu cuenta habitual del Centro de Datos. Centro de Mando hereda esa misma sesión dentro del módulo integrado: no tiene formulario de inicio de sesión, registro ni creación de cuentas. La cartografía no debe abrirse como aplicación independiente en otra pestaña; si se visita su URL directamente, mostrará un enlace al acceso principal.

Si `goae_maps` ya contiene mapas de una versión anterior, se conservan. Si `goae_shared_state` ya contiene proyectos y demás datos, la aplicación los lee desde esa fila y no realiza una carga inicial encima de ella.

## Configuración

- `config.js`: URL y clave pública de Supabase.
- `index.html`: aplicación principal.
- `auth.js`: puerta de acceso institucional existente.
- `app.js`: módulos del Centro de Datos y almacenamiento compartido.
- `centro-mando/index.html`: módulo cartográfico con sesión heredada del Centro de Datos.
- `supabase/integracion_goae.sql`: única migración nueva para la integración.

## Seguridad y permisos

El módulo cartográfico valida el perfil en `goae_profiles` y exige `status = 'approved'` (o administrador), utilizando la misma identidad autenticada del Centro de Datos. Las políticas de las tablas nuevas usan `goae_is_approved()` y `goae_is_admin()` existentes. No se debe cambiar ni sustituir ese sistema por `profiles` sin una migración de identidades explícita.

Los perfiles `approved`, `revoked` y sus permisos se mantienen como están. No se promueven automáticamente usuarios ni se crean perfiles faltantes.

## Integridad y concurrencia

- El estado general del Centro de Datos usa comparación del `updated_at` anterior antes de guardar. Si otro usuario modifica el estado simultáneamente, la aplicación detecta el conflicto y conserva la copia local en lugar de sobrescribir silenciosamente la versión remota.
- Los mapas usan la columna `revision` y actualizaciones condicionales por revisión. Si detectan una edición simultánea, no envían el cambio en conflicto y avisan al usuario.
- `localStorage` es una copia de trabajo/respaldo del navegador, no la fuente compartida cuando Supabase está conectado.

## Copias de seguridad

La función SQL `goae_create_snapshot` crea una instantánea lógica manual del estado compartido y de los mapas. No reemplaza las copias de seguridad físicas de Supabase ni PITR. Activa los backups automáticos/PITR en el panel de Supabase según la retención que necesites.

## Validación realizada y límites

Se verificó la integridad de los ZIP de entrada, la estructura del proyecto, la sintaxis JavaScript con Node y la integridad del ZIP de salida. No se dispone de acceso a tu proyecto Supabase ni a tu despliegue GitHub/Vercel, por lo que no se ha podido probar un inicio de sesión real, las políticas RLS en producción, Realtime entre dos cuentas ni la generación efectiva de PDFs en tu entorno. No publiques sobre producción sin una copia de seguridad y una comprobación final con dos cuentas autorizadas.
