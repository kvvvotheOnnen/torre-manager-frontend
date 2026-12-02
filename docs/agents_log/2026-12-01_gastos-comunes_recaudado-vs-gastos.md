# 2026-12-01 — Gastos comunes: métrica recaudado vs gastos hechos

## Contexto

- **Branch:** `feature/koke/gastos-comunes-recaudado-vs-gastos/2026-12-01`
- Se pidió una nueva métrica en el módulo de gasto común de administrador:
  “gasto común recaudado versus gastos hechos”.
- Los “gastos hechos” corresponden al gasto ordinario del período seleccionado
  (`total_gastos_ordinarios`). Por defecto se selecciona el último período
  generado, por lo que coincide con la última boleta.
- El “recaudado” es el monto recaudado actual (boletas pagadas).

## Cambios realizados

- `lib/features/gastos_comunes/domain/entities/metricas_gasto_comun.dart`
  - Nuevo campo `montoGastosOrdinarios` y getters `balanceGastos` y
    `porcentajeCoberturaGastos`.
- `lib/features/gastos_comunes/data/models/metricas_gasto_comun_dto.dart`
  - Parsea `monto_gastos_ordinarios`.
- `lib/features/gastos_comunes/presentation/widgets/metricas_gasto_comun_view.dart`
  - Nueva tarjeta “Recaudado vs gastos hechos” con cifras de recaudado y gasto
    ordinario, barra de cobertura, porcentaje y balance (superávit/déficit).
  - Manejo del caso sin gastos ordinarios para evitar división por cero.
- Tests: DTO y fixtures de la pantalla actualizados con el nuevo campo.

## Decisiones de diseño

- La tarjeta es dedicada y de ancho completo, debajo del donut y la serie de
  recaudación.
- La barra se limita a 100% visualmente, pero el porcentaje muestra el valor
  real por si la recaudación supera el gasto ordinario.
- Se usa el recaudado total existente, sin alterar su cálculo.

## Verificación

- `flutter analyze`: sin problemas.
- `flutter test`: 153/153 tests OK.
- `flutter test test/features/gastos_comunes`: 22/22 tests OK.

## Pendientes

- Revisar visualmente la tarjeta en escritorio y móvil.
- Push manual de la rama.
