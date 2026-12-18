# GOAE · Centro de Datos — versión azul corregida

Aplicación web estática con Supabase como backend compartido. Conserva el emblema y los diez módulos de navegación del proyecto.

## Antes de usarla
Esta entrega contiene la integración de frontend y un único script SQL. **No se ha podido ejecutar contra tu proyecto Supabase ni validar con cuentas reales desde aquí.** Debe probarse con cuentas de ensayo antes de introducir información institucional.

## Configuración de Supabase
1. Crea un proyecto en https://supabase.com/dashboard.
2. En `SQL Editor` crea una consulta nueva.
3. Copia y pega íntegramente `supabase/GOAE_SUPABASE_TODO_EN_UNO.sql` y ejecútalo una vez.
4. En `Project Settings → API` copia la Project URL y la clave `publishable` (o la `anon` pública heredada).
5. Pega esos dos valores en `config.js`. No uses nunca `service_role`, `sb_secret` ni la contraseña de la base de datos en el navegador.
6. En Authentication configura la URL de tu despliegue Vercel como Site URL y Redirect URL. Para pruebas iniciales, confirma el correo si Supabase lo solicita.

## Primer administrador
1. Publica el sitio y abre su URL.
2. En la pantalla inicial selecciona `Solicitar acceso` y crea tu propia cuenta.
3. En Supabase abre `Authentication → Users`, copia el UUID de esa cuenta.
4. En SQL Editor ejecuta esta consulta, sustituyendo el texto por tu UUID:
   ```sql
   update public.profiles
   set role = 'admin', access_state = 'approved'
   where id = 'PEGA-AQUI-EL-UUID';
   update public.access_requests
   set status = 'approved', reviewed_at = now()
   where user_id = 'PEGA-AQUI-EL-UUID';
   ```
5. Cierra sesión y vuelve a entrar. A partir de ahí podrás aprobar o rechazar nuevas solicitudes desde `Personal logístico`.

## Roles y permisos
- `admin`: puede crear, modificar y eliminar proyectos, tareas, incidencias y eventos; subir, editar metadatos y eliminar documentos; revisar solicitudes y editar los datos/roles de los perfiles.
- `logistics_member` y `project_lead`: lectura de los datos compartidos, según lo solicitado.
- Las restricciones importantes se aplican mediante Row Level Security (RLS), no solo ocultando botones.

## Módulos
Panel de mando, Proyectos, Tareas, Incidencias, Calendario, Informes, Archivo documental, Personal logístico, Registro de actividad y Configuración.

El archivo documental almacena los binarios en el bucket privado `goae-documents` (máximo configurado: 50 MB) y guarda sus metadatos en la tabla `documents`. Las descargas usan enlaces firmados temporales.

## GitHub y Vercel
Sube el contenido de esta carpeta a la raíz del repositorio. En Vercel usa Framework Preset `Other`, Root Directory `./`, Build Command vacío y Output Directory `.`. Después de cambiar `config.js`, haz commit y espera el nuevo despliegue.

## Lista de pruebas obligatoria antes de producción
Usa dos cuentas de prueba y un archivo no sensible:
- cuenta pendiente no puede consultar registros;
- administrador puede aprobar y rechazar solicitudes;
- usuario aprobado no administrador puede consultar pero no escribir;
- administrador puede crear/editar/eliminar cada tipo de registro;
- metadatos de documentos se pueden editar y el archivo se descarga desde otra cuenta aprobada;
- una modificación aparece en la segunda sesión mediante Realtime;
- cerrar sesión y volver a entrar mantiene el acceso correcto;
- comprueba que las URLs de descarga expiran y que usuarios no autorizados no acceden al bucket.

## Limitaciones conocidas
- El informe se genera mediante la función de impresión del navegador (Guardar como PDF).
- El calendario muestra eventos en una lista cronológica; no es una cuadrícula mensual.
- La gestión de personal edita perfiles y roles de acceso; no es un sistema de recursos humanos ni una planificación de turnos.
- El esquema SQL es de instalación inicial para un proyecto nuevo. No lo ejecutes sobre una base de datos con información existente sin copia de seguridad y revisión.
- No se ha certificado aún el funcionamiento real de Supabase Realtime, Storage, RLS o el SQL en tu instancia: completa la lista de pruebas antes de cargar datos reales.
