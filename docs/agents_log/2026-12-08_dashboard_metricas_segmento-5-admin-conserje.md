# Dashboard de métricas - Segmento 5: paneles admin y conserje

- **Fecha:** 2026-12-08
- **Branch:** `feature/koke/dashboard-metricas/2026-12-08`
- **Repositorio:** `torre_manager_frontend`

## Contexto

Se reemplaza la grilla central de módulos por métricas operativas en los
dashboards de administrador y conserje.

## Cambios realizados

- Nuevo widget `MetricasOperativasDashboardView` con:
  - resumen compacto de gastos comunes;
  - estado de votaciones;
  - unidades con y sin residentes;
  - pendientes de reservas, paquetes y marketplace.
- Accesos directos desde cada sección a su módulo.
- Estado de carga, error, reintento y refresco.
- El administrador solicita y refresca métricas al cambiar de proyecto.
- El conserje muestra solo las secciones que devuelve el backend; no ve gastos ni votaciones.
- Se eliminó la grilla de tarjetas de módulos en ambos paneles.
- Se actualizaron las pruebas del dashboard de administrador.
- Nueva prueba del widget para el subconjunto de métricas del conserje.

## Decisiones de diseño

- El backend sigue siendo la fuente de verdad de qué métricas puede ver cada rol.
- Las tarjetas operativas enlazan al módulo correspondiente.
- Los botones de sección son compactos para evitar desbordes en móvil.
- El sidebar se mantiene como única vía de navegación entre módulos.

## Verificación

- `flutter analyze`: sin problemas.
- `flutter test test/features/dashboard`: 27 pruebas en verde.

## Pendientes

- Segmento 6: dashboard central del residente.
