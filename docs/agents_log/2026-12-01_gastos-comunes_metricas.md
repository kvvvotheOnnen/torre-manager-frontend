# 2026-12-01 — Gastos comunes: métricas (task 16)

## Contexto

- **Branch:** `feature/koke/metricas-gasto-comun/2026-12-01`
- Reemplaza el placeholder de métricas por dos gráficos reales preparados para
  recibir la señal de pago de la task 17.

## Cambios realizados

- Entidades, DTOs, DataSource, repositorio y caso de uso de métricas.
- `MetricasGastoComunBloc` registrado en `main.dart`.
- Nueva vista `MetricasGastoComunView`:
  - Selector de período.
  - Tarjetas de unidades totales, pagadas, porcentaje y monto recaudado.
  - Donut de unidades pagadas vs pendientes con `CustomPainter`.
  - Gráfico de barras de recaudación de los últimos 6 períodos.
  - Estado vacío cuando no hay períodos generados.
  - Estado de error, carga y botón de actualización.
- Tests de DTO y de la vista de métricas, incluyendo estado vacío.

## Decisiones de diseño

- Gráficos propios, sin agregar una librería nueva.
- El período más reciente se selecciona por defecto.
- El bloque de métricas se recarga al abrir la sección y al cambiar de período.
- La task 17 puede disparar `MetricasSolicitadas` después de registrar un pago.

## Verificación

- `flutter analyze`: sin problemas.
- `flutter test`: 151/151 tests OK.

## Pendientes

- Task 17: integración de pagos y actualización de boletas a `pagada`.
- Nuevos gráficos en la sección de métricas.

## Ajuste posterior: gráfico de recaudación

- Se reemplazó el gráfico de barras por un gráfico de línea suave con área
  degradada.
- Se mantuvieron la tarjeta, el header, el monto total y la altura del gráfico.
- Se agregaron puntos, etiquetas de monto, meses, tooltip y resaltado del
  período seleccionado.
- En móvil el gráfico permite desplazamiento horizontal cuando hay muchos
  períodos.
- `flutter analyze` limpio y `flutter test` 153/153 OK.
