# GOAE – Centro de Datos

Proyecto basado directamente en el ZIP verde original entregado por el usuario.

## Se ha respetado

- Interfaz y paleta verde original: `styles.css` y `local.css` se conservan sin cambios.
- Emblema oficial: `emblema-goae.png` se conserva byte por byte desde el ZIP original.
- No se ha añadido pantalla de acceso, registro, autenticación ni login.
- Se mantienen los módulos y la navegación originales.

## Mejoras incluidas en esta entrega

- Notas y observaciones en proyectos, tareas e incidencias.
- Informe general imprimible con proyectos, tareas, incidencias, notas y actividad registrada.
- Informe individual por proyecto, tarea o incidencia, disponible desde cada fila y desde el módulo Informes.
- Marca de agua del emblema oficial en los informes.
- Los botones de Archivo documental y Personal informan claramente que esas funciones todavía no están implementadas; no se han retirado ni se simula que funcionen.

## Estado y limitaciones importantes

**Esta entrega no tiene sincronización multiusuario en tiempo real.** El proyecto original almacena los registros en `localStorage`, es decir, en el navegador y dispositivo donde se introducen. No sería correcto afirmar que otro usuario verá los cambios en su equipo.

No se ha añadido sincronización pública anónima a Supabase: permitir lectura y escritura sin iniciar sesión puede exponer y permitir modificar información institucional a cualquier persona que obtenga la URL y la clave pública de la aplicación. Para activar sincronización entre dispositivos hace falta acordar un mecanismo seguro de acceso compartido. Como se ha indicado expresamente que no se desea ningún login, no se ha activado una política pública que exponga los datos.

El archivo `supabase/schema.sql` se conserva como referencia heredada, pero **no está conectado al frontend** y no debe ejecutarse esperando que active la sincronización.

## Cómo abrir

1. Extrae el ZIP.
2. Abre `index.html` con un navegador moderno.
3. Los datos se guardan en el almacenamiento local de ese navegador.
4. Para los informes, permite ventanas emergentes y selecciona «Imprimir / Guardar como PDF».

## Comprobaciones realizadas

- Sintaxis JavaScript comprobada con `node --check`.
- Verificación de que `styles.css`, `local.css` y `emblema-goae.png` coinciden byte por byte con el ZIP verde original recibido como base.
- No se ha realizado una prueba de integración en un despliegue web ni una prueba multiusuario.
