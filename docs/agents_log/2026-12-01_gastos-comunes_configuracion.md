# 2026-12-01 — Gastos comunes: configuración y boletas del residente (task 15)

## Contexto

- **Branch:** `feature/koke/configuracion-gasto-comun/2026-12-01`
- La task 15 pide configurar el cobro de gasto común, definir el día de
  generación, guardar totales del período, generar boletas y mostrarlas al
  residente.
- Se mantuvo el shell del módulo creado en la task 14.

## Cambios realizados

- Feature `gastos_comunes`:
  - Entidades, DTOs, DataSource, repositorio y casos de uso para configuración,
    período, historial y boletas.
  - `ConfiguracionGastoComunBloc` y `BoletasGastoComunBloc` registrados en
    `main.dart`.
- Pantalla administrativa:
  - “Configuración del gasto común” ahora muestra:
    - Configuración general: día de generación, fondo de reserva, interés por
      mora y tarifa m³.
    - Alícuotas por tipo de unidad con total acumulado y advertencia si no
      suma 100%.
    - Período mensual con totales, guardado y botón “Generar ahora” con
      confirmación.
  - “Historial de cambios” muestra usuario, fecha/hora y resumen.
  - “Métricas” y “Visor de pagos” siguen como placeholder.
- Pantalla del residente:
  - `/residente/gastos-comunes` ahora muestra las boletas de sus unidades.
  - Detalle de boleta con desglose y total a pagar, sin botón de pago.
- Notificaciones: el tipo `gasto_comun` navega a la pantalla de gastos del
  residente.
- Rutas nuevas en `AppConfig`.

## Decisiones de diseño

- La UI trabaja con porcentajes (0-100) y convierte a decimal para la API.
- La alícuota se muestra con hasta 4 decimales para no perder precisión.
- La generación manual está deshabilitada si el período ya fue generado.
- El formulario de configuración y el de período usan validaciones separadas.
- Se mantiene el placeholder de métricas y visor de pagos hasta sus tasks.

## Verificación

- `flutter analyze`: sin problemas.
- `flutter test`: 134/134 tests OK.
- Tests nuevos de pantalla de configuración, historial y boletas del residente.

## Pendientes

- Cargos individuales, lecturas, multas, saldo e interés.
- Pago de boletas.
- Validación visual en runtime con datos reales.
- Push manual de la rama.

## Ajuste posterior: ayudas contextuales

- Se agregaron iconos `?` en las tres secciones de configuración:
  - Configuración general.
  - Alícuotas por tipo de unidad.
  - Período mensual.
- En escritorio muestran la descripción al pasar el mouse; en móvil se
  despliegan al tocar el icono mediante `Tooltip` con `TooltipTriggerMode.tap`.
- Se agregó una prueba que verifica los tres iconos y el despliegue del texto
  de ayuda.

## Ajuste posterior: inputs numéricos robustos

- Se agregó `numeros_gasto_comun.dart` con parsers para porcentajes y montos.
- Alícuotas y tasas aceptan coma o punto como separador decimal.
- Los montos CLP aceptan `1973335`, `1.973.335` o `1,973,335`; se normalizan
  a dígitos antes de enviarlos.
- El total de alícuotas se recalcula en vivo al escribir y se muestra con coma.
- Se bloquea guardar la configuración y generar boletas si la suma de
  alícuotas no es 100%.
- Se agregaron formatters de entrada, textos de ayuda y validaciones más
  claras.
- Tests nuevos de parsers y de actualización en vivo del total.

## Ajuste posterior: historial con antes/después

- `CambioGastoComun` ahora incluye `cambios` y se agregó la entidad
  `CambioCampoGastoComun`.
- El DTO tolera historiales antiguos sin detalle de cambios.
- La tarjeta del historial muestra un botón expandible “Ver cambios (N)”.
- Cada cambio se presenta como etiqueta, antes → después, formateando
  porcentajes, montos y enteros.
- Tests nuevos del DTO y del despliegue del detalle.
