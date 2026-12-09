# 2026-12-09 - Gastos Comunes - Multas por unidad (Frontend)

## Contexto

Se agregó la sección “Multas” e “Historial de multas” al módulo de gasto común del administrador y la selección de pago gasto común / gasto común + multa en la vista del residente.

Rama: `feature/koke/gastos-comunes-multas/2026-12-09`

## Cambios realizados

- Capa de datos/dominio:
  - Entidades `MultaUnidad` y `UnidadMulta`, DTOs y endpoints en `AppConfig`.
  - Repositorio y casos de uso de listar unidades, listar multas, listar historial, crear y eliminar.
  - `IniciarPagoGastoComunUseCase` acepta `incluirMultas`.
- Admin:
  - Nuevas secciones en `GastosComunesScreen`: “Multas” e “Historial de multas”.
  - Formulario con buscador de unidad, monto CLP formateado y motivo.
  - Listado de multas activas con eliminación confirmada.
  - Historial con estado, unidad, monto, motivo, administrador creador y datos de eliminación/pago.
  - Bloc `MultasGastoComunBloc` y registro de dependencias.
- Residente:
  - Tarjeta de boleta muestra gasto común + multa y total combinado.
  - Diálogo de pago con opción “Pagar solo gasto” y “Pagar gasto + multa”; la primera se oculta cuando la multa es obligatoria.
  - Detalle de boleta muestra el total combinado y aviso de obligatoriedad.

## Decisiones de diseño

- Se mantuvo `MultaGastoComun` como resumen del estado de cuenta del residente y se agregó `MultaUnidad` para la gestión administrativa.
- El monto de la multa no se suma al campo de gasto común en la boleta; se presenta como adicional y se envía la decisión al backend.
- El historial conserva altas, eliminaciones y pagos.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 288 pruebas aprobadas.

## Pendientes

- Evaluar notificación al residente al crear una multa.
- Evaluar acción para pagar una multa pendiente cuando aún no existe nueva boleta.
