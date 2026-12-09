# Dashboard de métricas - Segmento 4: datos y blocs

- **Fecha:** 2026-12-08
- **Branch:** `feature/koke/dashboard-metricas/2026-12-08`
- **Repositorio:** `torre_manager_frontend`

## Contexto

Se prepara la capa de datos del frontend para consumir los endpoints de métricas
operativas y del resumen de residente, sin cambiar todavía la interfaz.

## Cambios realizados

- Rutas nuevas en `AppConfig`:
  - `/api/dashboard/metricas`;
  - `/api/dashboard/residente`.
- Entidades de dominio para métricas operativas y resumen de residente.
- DTOs de serialización para ambos endpoints.
- DataSource único con `ApiClient`.
- Repositorio con traducción de errores a `Failure`.
- Casos de uso para cada endpoint.
- Blocs `MetricasDashboardBloc` y `ResumenResidenteBloc` con estados de carga,
  éxito, error y limpieza.
- Providers, cierre y limpieza de sesión en `main.dart`.
- Pruebas de DTOs y blocs.

## Decisiones de diseño

- Las entidades no conocen JSON ni HTTP.
- Los DTOs toleran secciones nulas del backend.
- Los blocs distinguen carga inicial de refresco forzado.
- La limpieza de sesión reinicia ambos blocs para no mostrar datos de un usuario anterior.

## Verificación

- `flutter analyze`: sin problemas.
- `flutter test test/features/dashboard`: 26 pruebas en verde.

## Pendientes

- Segmento 5: dashboards de administrador y conserje.
