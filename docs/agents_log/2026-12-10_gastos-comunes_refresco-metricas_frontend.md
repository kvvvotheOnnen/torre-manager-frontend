# 2026-12-10 — Gastos comunes: refresco de métricas al generar un periodo

- **Branch:** `feature/koke/metricas-gasto-comun-refresco/2026-12-10`
- **Repositorio:** frontend (sin cambios en backend)

## Contexto

Las métricas de gasto común (dashboard central de admin y pestaña Métricas del módulo) no reflejaban un periodo recién generado. El backend las calcula en vivo en cada request y no tiene caché; el desfase estaba en el frontend:

- `MetricasDashboardBloc` vive toda la sesión y `MetricasDashboardSolicitadas` no hacía nada si ya estaba `cargado`.
- `MetricasGastoComunBloc` recargaba manteniendo el periodo seleccionado previo, así que el periodo nuevo no quedaba seleccionado.
- La generación de boletas (`ConfiguracionGastoComunBloc`) no notificaba a los blocs de métricas.

## Cambios

- `MetricasDashboardBloc`: con datos cargados, `Solicitadas` recarga en segundo plano sin emitir `cargando`. Si falla, conserva las métricas anteriores. Así, al volver al dashboard se reflejan también los periodos generados por el proceso diario del backend.
- `MetricasGastoComunBloc`:
  - Nuevo campo de estado `periodoFijado`, que solo se fija al elegir un periodo en el selector. Sin selección manual, las recargas piden el periodo más reciente.
  - Nuevo evento `PeriodoMetricaGenerado(periodo)`: muestra el periodo generado y libera la selección manual.
- `ConfiguracionGastoComunState`: contador `generacionesExitosas`, que se incrementa con cada generación exitosa.
- `main.dart`: listener sobre el stream de configuración. Cuando el contador cambia, dispara `MetricasDashboardRefrescadas` y `PeriodoMetricaGenerado`.

## Decisiones de diseño

- Se usa un contador explícito en lugar de inferir el éxito por la transición `generando` true→false, porque el error también termina con `generando = false`.
- El cableado entre blocs se hace en `main.dart`, igual que los listeners existentes de auth y tenant, para no acoplar blocs entre sí.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: todos los tests pasan. Tests nuevos:
  - `test/features/gastos_comunes/refresco_metricas_gasto_comun_test.dart`
  - Dos casos nuevos en `test/features/dashboard/metricas_dashboard_bloc_test.dart`.

## Pendientes

- Prueba manual en la app:
  1. Generar un periodo.
  2. Volver al dashboard y confirmar que se ven el periodo y los montos nuevos.
  3. Revisar que la pestaña Métricas muestre el periodo nuevo seleccionado.
- El cableado de `main.dart` no tiene test automatizado; se cubren sus piezas (el contador y los eventos de los blocs).
