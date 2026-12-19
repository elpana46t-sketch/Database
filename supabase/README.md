# Supabase — sincronización compartida GOAE

## Activar el almacenamiento entre ordenadores (sin login)

1. En tu proyecto Supabase, abre **SQL Editor**.
2. Ejecuta el archivo `shared_storage.sql` (no hace falta ejecutar `schema.sql` para esta función).
3. En Supabase, copia la **Project URL** y la clave **publishable** (o `anon` heredada).
4. Abre `config.js` y sustituye los dos valores de ejemplo por esos datos.
5. Publica de nuevo toda la carpeta `GOAE_Centro_de_Datos` en tu hosting. Todos los ordenadores deben entrar en la misma dirección web publicada.
6. Abre la aplicación en dos equipos. En Configuración debe aparecer “Sincronización en tiempo real activa”. Crea una operación en uno y comprueba que aparece en el otro.

No se requiere cuenta, contraseña ni pantalla de acceso.

## Aviso de seguridad importante

La modalidad sin login utiliza políticas públicas para que todos los visitantes puedan leer y modificar el estado compartido. Cualquier persona que conozca la dirección de la aplicación y su configuración pública podría acceder a los datos y alterarlos. No incluyas información sensible, datos personales ni información operativa reservada. La clave `service_role` nunca debe ponerse en `config.js`.

## Sobre los datos anteriores

Al conectarse por primera vez, si la tabla está vacía, la aplicación carga en ella los datos locales de ese primer equipo. Si ya hay datos en Supabase, esos datos compartidos prevalecen y se muestran en el equipo que se conecta. Por eso, antes de conectar, conserva una copia del ZIP y exporta o anota los registros locales que necesites recuperar.

## Diagnóstico

- “Pendiente de configurar Supabase”: falta editar `config.js` o volver a publicar.
- “No conectado”: revisa URL, clave, SQL y que `goae_shared_state` exista.
- “Sincronización en tiempo real activa”: conexión lista.
