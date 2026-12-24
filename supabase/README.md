# Supabase — GOAE integrado

La base de datos de destino es el proyecto Supabase que ya utiliza GOAE Centro de Datos. No crees un proyecto nuevo. No ejecutes los scripts `schema.sql`, `auth.sql` ni `shared_storage.sql` sobre la base existente: esos archivos pertenecen a la instalación original y podrían no corresponder al estado actual.

Para esta integración, el único SQL nuevo es `integracion_goae.sql`. Antes de ejecutarlo, crea/descarga una copia de seguridad de Supabase. El script es aditivo y no elimina registros existentes.

Configura `../config.js` con Project URL y clave pública `anon`/`publishable`. Nunca publiques `service_role`. Después ejecuta `integracion_goae.sql` y despliega la carpeta completa.
