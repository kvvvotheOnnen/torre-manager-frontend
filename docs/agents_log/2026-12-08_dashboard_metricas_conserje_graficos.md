# Dashboard de métricas - Gráficos del conserje

- **Fecha:** 2026-12-08
- **Branch:** `feature/koke/dashboard-metricas/2026-12-08`
- **Repositorio:** `torre_manager_frontend`

## Contexto

Se aplicó al dashboard de conserje el mismo lenguaje visual de gráficos
compactos usado en administrador, limitado a las métricas que el conserje
puede ver.

## Cambios realizados

- Nuevas tarjetas reutilizables en `metricas_cards.dart`:
  - `MetricasUnidadesCard` con dona con/sin residentes.
  - `MetricasPendientesCard` con barras de reservas, paquetes y marketplace.
- El dashboard de administrador ahora reutiliza esas tarjetas.
- Nuevo `MetricasConserjeDashboardView`:
  - fila de 2 tarjetas en escritorio;
  - apilado en móvil;
  - sin gastos comunes ni votaciones.
- Hero del conserje compactado: se eliminaron los chips decorativos de
  Paquetes / Accesos / Avisos.
- Se eliminó la vista operativa antigua y su prueba.
- Nueva prueba del dashboard de conserje para escritorio y móvil.

## Decisiones de diseño

- No se agregaron métricas ni cambios de backend.
- Se reutilizan `DonutChart` y `HorizontalBarChart`.
- La fila de tarjetas usa alturas fijas compactas para evitar scroll innecesario.
- Ante secciones nulas, la tarjeta restante ocupa el ancho disponible.

## Verificación

- `flutter analyze`: sin problemas.
- Suite completa frontend: **269 pruebas en verde**.
- Pruebas específicas del dashboard de conserje: escritorio y móvil sin overflow.

## Pendientes

- Rediseñar las métricas del residente en una tarea posterior.
