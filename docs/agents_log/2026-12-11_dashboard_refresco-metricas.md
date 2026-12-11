# 2026-12-11 - Dashboard: métricas que no se actualizaban al volver de un módulo

- **Branch:** `feature/koke/metricas-dashboard-refresco/2026-12-11` (desde `dev`).

## Contexto
Después de aprobar una solicitud de residente, el dashboard de administrador seguía mostrando los valores anteriores de solicitudes pendientes y de unidades con residentes.

## Causa
- El backend calcula las métricas en cada petición, sin caché.
- `MetricasDashboardBloc` es global y solo pedía métricas en estos casos:
  - en `initState` del dashboard;
  - al cambiar de proyecto;
  - al generar un periodo de gasto común;
  - con el botón de reintentar.
- Los módulos se abren con `context.push`. El dashboard queda montado debajo y, al volver (con atrás o con «Panel», que usa `go`), se reutiliza sin volver a pasar por `initState`.
- `ResumenResidenteBloc`, del dashboard del residente, tenía el mismo patrón y además ignoraba `ResumenResidenteSolicitado` si ya estaba cargado.

## Cambios
- Nuevo widget `RefrescarAlVolverAlPanel`, en `presentation/widgets`:
  - escucha `GoRouter.routerDelegate` y llama a `onVolver` cuando la ruta visible vuelve a ser `/dashboard`;
  - con `push`, la `uri` de la configuración no cambia, así que se usa `currentConfiguration.last.matchedLocation`.
- Los dashboards de administrador, conserje y residente envuelven su contenido con ese widget:
  - administrador y conserje despachan `MetricasDashboardSolicitadas`;
  - residente despacha `ResumenResidenteSolicitado`.
- `ResumenResidenteBloc`: si el resumen ya está cargado, `ResumenResidenteSolicitado` recarga en segundo plano, sin spinner, y conserva los datos si la recarga falla. Es el mismo patrón que `MetricasDashboardBloc`.

## Decisiones
- Se escucha al router en vez de modificar los más de 15 `context.push` del dashboard: cubre cualquier forma de volver y los accesos futuros.
- La recarga es silenciosa para no hacer parpadear el panel en cada vuelta.

## Verificación
Tests:
- `refrescar_al_volver_al_panel_test.dart` (4): `pop`, `go`, vueltas repetidas y permanencia en el panel.
- `admin_dashboard_screen_test.dart`: volver de un módulo hace una segunda petición de métricas. Falla sin el cambio.
- `resumen_residente_bloc_test.dart` (2): recarga en segundo plano y conservación del resumen si la recarga falla. Fallan sin el cambio.

Resultados:
- `flutter analyze` no encuentra problemas.
- `flutter test`: 376 tests pasan.

## Pendientes
- Prueba manual en dev: aprobar una solicitud, volver al panel y ver las métricas actualizadas.
