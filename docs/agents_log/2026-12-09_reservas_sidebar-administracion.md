# 2026-12-09 — Reservas: administración de instalaciones extra en sidebar

- **Fecha:** 2026-12-09
- **Rama:** `feature/koke/reservas-bloqueo-dias/2026-12-09`
- **Módulo:** Reservas de espacios comunes

## Contexto

Se reorganizó la gestión de instalaciones extra para que funcione como el
módulo de Gastos comunes: cada funcionalidad administrativa tiene su propio
apartado en la barra lateral y la vista central muestra solo la sección
seleccionada.

## Cambios

### `reservas_secciones_sidebar.dart`

Se extrajo la construcción de las secciones administrativas con sus permisos:

- Solicitudes.
- Historial.
- Precios, solo con `reservas.configurar_precio`.
- Bloqueos, solo con `reservas.bloquear`.
- Historial de bloqueos, solo con `reservas.bloquear`.

La sección se muestra bajo el grupo `Instalaciones extra`.

### `ReservasScreen`

- El sidebar recibe las nuevas secciones mediante `extras`.
- Se mantiene el ítem de módulo “Gestión de reservas”.
- Se eliminaron los botones/chips administrativos de la parte central.
- El mini calendario de solicitudes se movió al apartado **Solicitudes**.
- Se separó **Bloqueos** (solo calendario) de **Historial de bloqueos**
  (solo listado).
- El residente conserva los botones “Reservar” y “Mis reservas”.

## Consecuencias de permisos

- El conserje ahora ve también **Bloqueos** e **Historial de bloqueos**.
- Puede bloquear y desbloquear días.
- No ve **Precios**, porque la edición del precio de referencia sigue siendo
  exclusiva del administrador.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test test/features/reservas`: 32 pruebas aprobadas.
- `flutter test`: 288 pruebas aprobadas.
- Se actualizó la prueba del sidebar para el caso conserje.

## Pendientes

- Prueba visual en escritorio y móvil con administrador, conserje y residente.
- Merge a `dev` después de la revisión.
- No se hizo push.
