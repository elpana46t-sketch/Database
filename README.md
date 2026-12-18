# GOAE – Centro de Datos

## Qué contiene esta entrega

Se ha continuado sobre la versión local funcional recibida, conservando su estructura HTML/CSS/JavaScript, navegación y módulos existentes. Se ha incorporado el emblema oficial que acabas de adjuntar (con el fondo negro exterior convertido a transparencia), manteniendo el nombre de archivo que ya utiliza la interfaz: `emblema-goae.png`.

Se añade `supabase/schema.sql` con una base inicial PostgreSQL: perfiles y roles, solicitudes de acceso, proyectos, tareas, incidencias, calendario, documentos, equipo, actividad/auditoría, políticas RLS, bucket privado y tablas preparadas para Realtime.

## Limitación importante: estado funcional

**No sería honesto presentar este ZIP como la aplicación multiusuario completa solicitada.** El frontend original sigue usando `localStorage` para proyectos, tareas e incidencias. No se ha conectado todavía a Supabase Auth, PostgreSQL, Realtime ni Storage. La autenticación con aprobación de cuentas, la administración de solicitudes, la gestión documental y de personal, y el calendario mensual compartido aún necesitan implementación en la interfaz.

El SQL es una base de backend que debe revisarse y probarse en un proyecto Supabase real antes de usar datos institucionales. No se han podido probar conexiones externas porque no se han proporcionado credenciales ni un proyecto Supabase. Tampoco se adjuntó el ZIP original de Fase I para comparar visualmente; se ha conservado la versión local recibida como referencia. El emblema recibido sí se ha incorporado.

## Ejecutar la versión local existente

1. Extrae el ZIP.
2. Abre `index.html` con Chrome, Edge o Firefox.
3. Los proyectos, tareas e incidencias se guardan en el navegador actual. No se comparten entre personas ni dispositivos.
4. El informe disponible es imprimible; en el diálogo del navegador puedes elegir «Guardar como PDF». Esta versión local no genera informes a partir de Supabase.

## Preparación inicial de Supabase

1. Crea un proyecto Supabase.
2. Abre **SQL Editor** y ejecuta `supabase/schema.sql` en un proyecto nuevo.
3. Configura Auth → Email y los parámetros de confirmación de correo y protección antiabuso.
4. Copia Project URL y la clave pública `anon`/publishable en `.env` a partir de `.env.example` cuando se implemente la conexión frontend.
5. Antes de almacenar datos reales, valida RLS con cuentas de prueba de los tres roles.

**Las variables de entorno todavía no son consumidas por el frontend de esta versión.** Añadirlas por sí solo no activa el modo multiusuario.

## Primer administrador

El trigger SQL crea los nuevos perfiles como `pending` y rol `logistics_member`. Para el bootstrap inicial, después de crear y verificar una cuenta de confianza en Supabase Auth, ejecuta en SQL Editor como propietario del proyecto (sustituye el UUID):

```sql
update public.profiles
set role = 'admin', access_state = 'approved'
where id = 'UUID-DE-LA-CUENTA-CONFIABLE';

update public.access_requests
set status = 'approved', reviewed_at = now()
where user_id = 'UUID-DE-LA-CUENTA-CONFIABLE';
```

No expongas ni compartas la clave `service_role`. La función `public.goae_review_request(...)` queda disponible para el flujo de aprobación que se debe conectar a la futura pantalla administrativa.

## Despliegue estático de la versión local

1. Crea un repositorio privado en GitHub y sube el contenido de esta carpeta.
2. Importa el repositorio en Vercel.
3. Selecciona preset **Other**, sin comando de build y con directorio de salida `.`.
4. Ten presente que el despliegue actual seguirá siendo local por navegador; no se convierte en multiusuario hasta conectar y probar la capa Supabase.

## Comprobaciones realizadas en este paquete

- Inspección del ZIP recibido (6 archivos).
- Conservación de `index.html`, `styles.css`, `local.css` y `app.js`.
- Sustitución del recurso de emblema por el adjunto más reciente.
- Inclusión de esquema SQL, `.env.example`, `.gitignore` y `vercel.json`.
- No se declara validada la conexión Supabase ni el comportamiento multiusuario.


## Funciones añadidas en esta revisión
- Informe general imprimible con todas las operaciones/proyectos, tareas, incidencias, descripciones, notas, resoluciones y actividad registrada.
- Informe individual seleccionando una operación, con sus tareas, incidencias, notas y actividad relacionada.
- Emblema oficial adjunto incorporado como recurso gráfico y marca de agua en informes; no se ha redibujado.
- Archivo documental local con carga, descarga y eliminación de archivos (límite 1,5 MB por archivo en esta versión).
- Directorio local de integrantes; añadir una persona no crea una cuenta de autenticación.
- El emblema de la barra lateral vuelve al panel de mando.

## Limitaciones que se mantienen y no se han ocultado
Esta base verde utiliza `localStorage`: los registros no se sincronizan entre usuarios o dispositivos. El directorio de integrantes no invita cuentas y el archivo documental no es un repositorio compartido. Para esas funciones hace falta conectar el frontend a Supabase (Auth, PostgreSQL, Storage y políticas RLS). No se ha eliminado ningún módulo existente.
