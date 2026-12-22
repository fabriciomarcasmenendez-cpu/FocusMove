# FocusMove

Aplicación móvil de bienestar digital para adolescentes, orientada a equilibrar el uso del celular con rutinas y actividades cotidianas.

## Objetivos
- Visualizar el tiempo de uso por aplicación.
- Configurar límites y pausas personalizadas.
- Organizar rutinas con calendario y recordatorios.
- Ofrecer actividades alternativas voluntarias, como caminar, descansar o completar una tarea.
- Mostrar el progreso sin penalizar al usuario.

## MVP
1. Panel de tiempo de pantalla.
2. Límites configurables por aplicación.
3. Pausas y actividades alternativas.
4. Calendario y notificaciones locales.

## Tecnologías propuestas
- Flutter y Dart para la interfaz.
- Android UsageStatsManager para estadísticas, con autorización del usuario.
- SQLite para datos locales.
- Integración nativa Android para investigar restricciones de acceso.

## Arquitectura propuesta
```
lib/
  models/
  screens/
  services/
  widgets/
android/
docs/
test/
```

## Roadmap
- [ ] Definir requisitos y diseñar pantallas.
- [ ] Crear proyecto Flutter.
- [ ] Implementar estadísticas de uso.
- [ ] Configurar límites y evaluar restricciones compatibles con Android.
- [ ] Crear calendario y recordatorios.
- [ ] Implementar actividades alternativas y progreso.
- [ ] Realizar pruebas y documentar instalación.

## Privacidad y seguridad
Los permisos deben ser explícitos y revocables. Priorizar datos locales, evitar recopilar información innecesaria y mantener accesibles las funciones esenciales del teléfono. Las actividades físicas serán opcionales, adaptables y sin exigencias de rendimiento.

## Estado
En planificación. La arquitectura y las tecnologías son propuestas; la aplicación aún no está implementada.

## Contribuciones
Las propuestas y reportes de errores se pueden registrar mediante Issues.
