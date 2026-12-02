# Frontend - Reserva de espacios comunes

- **Fecha:** 2026-12-01
- **Branch:** `feature/martin/control-acceso-notificaciones/2026-11-24`
- **Contexto:** Implementar en Flutter el módulo de reserva de espacios comunes con catálogo de espacios, calendario mensual por día completo, solicitud, historial y gestión con aprobación/rechazo.

## Cambios realizados

- Nueva feature `lib/features/reservas` con Clean Architecture:
  - Dominio: entidades `Reserva`, `EspacioReservable`, `DiaCalendario`, `CalendarioEspacio`, `UnidadReservable`, `TerminosReserva`, enums de estado, repositorio y 10 casos de uso.
  - Datos: DTOs, utilidades de parseo, datasource remoto con `ApiClient` y repositorio que traduce errores a `Failure`.
  - Presentación: `ReservasBloc`, utilidades de fechas en español y widgets de tarjeta de espacio, calendario, tarjeta de reserva, detalle, creación y rechazo.
- Pantalla `ReservasScreen` con detección de capacidades desde `FuncionesDashboardBloc`, pestañas Reservar/Mis reservas/Gestión y fallback por rol mientras cargan las funciones.
- Ruta pública `/reservas` registrada en `app_router.dart`; navegación desde el dashboard mediante `funcion_rutas.dart`.
- `AppConfig` con las rutas de la API de reservas.
- `main.dart` instancia y provee `ReservasBloc` con todos sus casos de uso.
- Test `test/features/reservas/reservas_bloc_test.dart` con repositorio falso para carga por rol, calendario, creación, aprobación, rechazo, cancelación, errores y refresco.

## Decisiones de diseño

- Tarjetas de espacio sin imágenes reales por ahora: se usa un marcador visual y el nombre; cuando exista `imagen` se muestra desde la API.
- Calendario mensual con colores: disponible, pendiente, ocupado y reserva propia. Los residentes no reciben información de reservas ajenas.
- La reserva se solicita para el día completo y requiere unidad, cantidad de personas, motivo, responsable y aceptación de términos.
- La gestión solo aparece con capacidad `reservas.gestionar`; la solicitud solo con `reservas.solicitar`.
- Se mantiene el patrón existente de `AppShell`, `AppTopBar`, `AppContent` y componentes del tema.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 140 tests aprobados, incluyendo los 9 nuevos del bloc de reservas.

## Pendientes

- Validación manual en dispositivo/emulador con el backend y la base migrada.
- Implementar en Superadmin la edición de imágenes y configuración de reserva de cada espacio.
- Evaluar carga de imágenes reales y ajustes visuales finales.
- Probar el flujo completo con usuarios administrador, conserje, propietario y residente.

## Ajustes posteriores

- Se corrigió el overflow vertical del calendario envolviendo `CalendarioReservaView` con `AppScrollView` dentro de `AppContent` en `ReservasScreen`, sin cambios de lógica ni API.
- Verificación posterior: `flutter analyze` sin issues y `flutter test` con 140 tests aprobados.

## Bandeja de solicitudes y mini calendario

- Se renombró la pestaña "Gestión" a "Solicitudes" en `ReservasScreen`.
- Se agregó el widget `mini_calendario_solicitudes.dart`: resumen mensual de las reservas del proyecto con navegación de mes y colores por estado (pendiente, aprobada, rechazada y cancelada).
- La vista de gestión ahora separa las solicitudes en categorías seleccionables: Pendientes, Aprobadas y Rechazadas.
- Las reservas canceladas se muestran dentro de "Rechazadas", pero conservan su estado "Cancelada" y una nota diferenciadora en la tarjeta.
- Verificación: `flutter analyze` sin issues y `flutter test` con 140 tests aprobados.

## Pestañas directas y encabezado simplificado

- Se eliminó la pestaña "Solicitudes" del selector principal de `ReservasScreen`.
- Las categorías ahora son pestañas directas para gestores: Pendientes, Aprobadas y Rechazadas, con sus contadores y el mini calendario mensual arriba.
- Se eliminó el selector interno duplicado de categorías dentro de la vista de gestión.
- Se quitó el encabezado "Reserva de espacios comunes" con su subtítulo de la parte superior del contenido para dejar más espacio al calendario y las listas.
- Verificación: `flutter analyze` sin issues y `flutter test` con 140 tests aprobados.

## Corrección de alerta roja vacía

- Se corrigió el renderizado de la alerta urgente en `ComunicadoCard`: el borde no uniforme con esquinas redondeadas impedía mostrar el contenido.
- La tarjeta ahora usa `ClipRRect`, borde uniforme y una franja roja interna de 4 px, manteniendo el diseño original.
- Verificación: `flutter analyze` sin issues y `flutter test` con 149 tests aprobados.

## Ajuste de cabecera en Tablero de noticias

- Se eliminó el encabezado "Tablero de noticias" y su subtítulo de la pantalla de alertas y noticias.
- El cambio aplica tanto a residentes como a administradores y conserjes, dejando el contenido directamente al inicio.
- Verificación: `flutter analyze` sin issues y `flutter test test/features/alertas_noticias/comunicados_bloc_test.dart` con 9 tests aprobados.
