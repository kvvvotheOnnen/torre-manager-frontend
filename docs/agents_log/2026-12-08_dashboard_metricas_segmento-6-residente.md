# Dashboard de métricas - Segmento 6: panel del residente

- **Fecha:** 2026-12-08
- **Branch:** `feature/koke/dashboard-metricas/2026-12-08`
- **Repositorio:** `torre_manager_frontend`

## Contexto

Se reemplaza la grilla central de módulos del residente por un resumen con
deuda, próximo gasto común, últimas noticias y votaciones.

## Cambios realizados

- Nuevo widget `ResumenResidenteDashboardView` con:
  - deuda pendiente y estado al día;
  - próximo gasto común con período, fecha de generación y monto;
  - últimas noticias con título y acceso a Alertas y noticias;
  - votaciones activas y cerradas recientes con semáforo verde/naranja/rojo.
- El residente solicita y refresca el resumen al cambiar de proyecto.
- Se eliminó la grilla de tarjetas de módulos del panel central.
- El sidebar de funciones se mantiene como vía de navegación.
- Nueva prueba del widget de resumen con los tres estados visuales de votación.

## Decisiones de diseño

- El semáforo usa el `estado_visual` calculado en backend.
- Los accesos a noticias, votaciones y gastos se resuelven desde cada tarjeta.
- Si no hay noticias o votaciones visibles, sus secciones no se muestran.
- Si no hay boletas pendientes, se informa que no hay gastos comunes pendientes.

## Verificación

- `flutter analyze`: sin problemas.
- `flutter test test/features/dashboard`: 28 pruebas en verde.

## Pendientes

- Segmento 7: integración, QA final y bitácora de cierre.
