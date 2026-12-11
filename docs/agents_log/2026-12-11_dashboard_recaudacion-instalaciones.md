# 2026-12-11 - Dashboard: tarjeta de recaudación de instalaciones extra

- **Branch:** `feature/koke/recaudacion-instalaciones/2026-12-11` (desde `dev`).

## Contexto
Los pagos de reservas de instalaciones extra no aparecían en el dashboard de administrador: «Recaudado» corresponde solo a gasto común. El backend expone ahora `recaudacion_reservas` en `GET /api/dashboard/metricas`.

## Cambios
- **Dominio:** entidad pura `MetricasRecaudacionReservasDashboard` y campo `recaudacionReservas` en `MetricasOperativasDashboard`, incluido en `tieneDatos`.
- **Datos:** `MetricasRecaudacionReservasDashboardDto` con `fromJson`, mapeado desde `recaudacion_reservas`.
- **Presentación:** nueva tarjeta `MetricasRecaudacionReservasCard` («Instalaciones extra»), en `metricas_cards.dart`:
  - muestra el monto del mes, la cantidad de pagos aprobados y el mes;
  - tiene un acceso a Reservas;
  - en escritorio va junto a «Pendientes de operación»; en móvil, apilada antes de los pendientes;
  - solo se muestra si el backend envía el dato.

## Decisiones
- Es una tarjeta aparte, para no alterar el balance ni el gráfico de recaudación de gasto común.

## Verificación
Tests:
- DTO: con la sección, sin ella, y con solo la recaudación.
- Dashboard de administrador: muestra la tarjeta, el monto y el texto del pago.

Resultados:
- `flutter analyze` no reporta problemas.
- `flutter test`: 377 tests pasan.

## Pendientes
- Prueba manual en dev, después del deploy del backend y del frontend.
