# Tiempo de uso en Android

En Inicio, pulsa **Abrir ajustes** y habilita el acceso de uso para FocusMove. Vuelve a la aplicación: el panel comprueba el permiso al reanudarse. Puedes revocarlo desde los ajustes de Android.

El puente nativo usa UsageStatsManager y consulta desde la medianoche local hasta el momento actual. Android puede devolver intervalos diarios completos que incluyen tiempo anterior a medianoche; los totales son aproximados y pueden incluir componentes del sistema. No equivalen necesariamente al tiempo de pantalla de Digital Wellbeing. El panel suma los tiempos por paquete; no se deben interpretar como tiempo de reloj exacto.

Los datos se consultan localmente y este módulo no los envía a un servidor. No se solicita acceso sin que el usuario abra Ajustes. No hay bloqueo de aplicaciones ni monitoreo en segundo plano.

## Verificación manual
1. Instalar en un dispositivo Android y abrir Inicio sin conceder acceso.
2. Abrir ajustes, conceder acceso a FocusMove y regresar.
3. Comprobar que aparecen los datos disponibles y que Actualizar vuelve a consultarlos.
4. Revocar el permiso y volver a la app; debe mostrarse de nuevo la solicitud de acceso.
5. Probar también en un dispositivo sin datos de uso disponibles.

La compilación y el comportamiento en un dispositivo real deben verificarse antes de publicar.
