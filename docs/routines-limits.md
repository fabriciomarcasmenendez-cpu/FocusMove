# Rutinas y límites
- Rutinas: pulsa +, escribe el nombre y elige una hora. Se guarda localmente y se programa un aviso diario. El icono de papelera elimina la rutina y cancela su alarma.
- Android 13 o posterior solicita permiso de notificaciones al crear una rutina. Si se deniega, habilítalo en Ajustes > Aplicaciones > FocusMove > Notificaciones. Las alarmas son inexactas: Android puede retrasarlas por ahorro de batería. Se reprograman tras reiniciar el dispositivo.
- Límites: activa el acceso de uso en Inicio, entra en Límites y edita el límite de una aplicación. Al actualizar esa pantalla se muestra si se alcanzó. Quitar elimina el límite.
- Son límites voluntarios: no bloquean otras aplicaciones ni generan avisos en segundo plano. El uso diario es aproximado, como se explica en usage-access.md.
- Los datos se guardan en preferencias privadas de Android. No hay sincronización ni servidor. Borrar los datos de la app elimina las rutinas y límites.

## Pruebas en dispositivo
Crear una rutina, cerrar y abrir la app, comprobar persistencia, esperar el aviso, eliminarla y verificar que no vuelve a aparecer. Probar permisos denegados y reinicio. Activar acceso de uso, establecer un límite y actualizar la pantalla tras alcanzarlo.

## Compilación
El flujo Android debug build de GitHub Actions genera un APK si las pruebas y la compilación terminan correctamente. No se ha verificado todavía en un dispositivo real.
