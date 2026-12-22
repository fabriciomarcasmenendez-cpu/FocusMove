# Configuración local

1. Instalar Flutter y Android Studio.
2. Ejecutar `flutter doctor` para revisar el entorno.
3. En la raíz del repositorio ejecutar `flutter create --platforms=android .` para generar los archivos nativos que faltan.
4. Ejecutar `flutter pub get`.
5. Conectar un dispositivo Android o iniciar un emulador y ejecutar `flutter run`.
6. Ejecutar `flutter test` para las pruebas.

La interfaz inicial incluye navegación y creación de rutinas en memoria. Las rutinas aún no se guardan al cerrar la app. El monitoreo, los límites y las notificaciones están pendientes.
