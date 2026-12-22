# Android nativo

Estructura inicial de integración Flutter para Android, con Kotlin y Gradle.

## Preparación

Requiere Flutter 3.29.3, JDK 17 y Android SDK. Desde la raíz del repositorio:

```bash
flutter create --platforms=android --no-pub .
flutter pub get
flutter run
```

El primer comando genera los archivos faltantes del wrapper de Gradle y los recursos de la plantilla. No usar --overwrite. Revisar los cambios generados antes de confirmarlos.

El wrapper binario y sus scripts no están incluidos todavía en el repositorio. La acción Android debug build genera los archivos faltantes en su entorno y prueba la compilación; no los confirma en Git.

## Alcance

MainActivity utiliza FlutterActivity. El manifiesto define el inicio y el tema. No se han implementado permisos de acceso a estadísticas de uso ni restricciones de otras aplicaciones. La compilación debe verificarse en un entorno con Flutter y Android SDK.
