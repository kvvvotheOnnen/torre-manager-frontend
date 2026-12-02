# 2026-12-01 — Gastos comunes: pasarela de pagos (task 17)

## Contexto

- **Branch:** `feature/koke/pasarela-pagos/2026-12-01`
- Se agregó el flujo de pago Webpay para residentes, la pantalla pública de
  resultado, el estado de cuenta del residente y el visor de pagos del
  administrador.

## Cambios realizados

- Dependencia `url_launcher`.
- Entidades, DTOs, DataSource, repositorio y casos de uso de:
  - pagos;
  - estado de cuenta;
  - inicio de pago.
- `BoletasGastoComunBloc` ahora carga el estado de cuenta y gestiona el inicio
  de pago.
- Nuevo `PagosGastoComunAdminBloc`.
- Módulo residente:
  - resumen de total pendiente, total pagado, multas y atrasos;
  - tarjetas de multas y atrasos con mensaje “Sin multas/Sin atrasos” cuando
    corresponde;
  - historial de pagos realizados y rechazados;
  - botón “Pagar” por boleta pendiente;
  - apertura del portal Webpay con `url_launcher`;
  - refresco automático al volver a la app.
- Pantalla pública `/pago/resultado` para pago aprobado, rechazado o cancelado.
- Visor de pagos administrativo con filtros por estado y período, datos de
  unidad, residente, monto, fecha, autorización y tarjeta.
- Ruta pública de resultado añadida al guard de autenticación.

## Verificación

- `flutter analyze`: sin problemas.
- `flutter test`: 153/153 tests OK.

## Pendientes

- Prueba manual con credenciales de integración Transbank y tarjetas de prueba.
- Configurar `FRONTEND_URL` y credenciales `TBK_*` en backend.
- Reembolsos y pagos parciales quedan fuera de alcance.

## Mensajes de error de pago

- El repositorio de gastos comunes ahora muestra el `message` enviado por el
  backend también en respuestas 503/500. Así, si falta configuración de
  Transbank, la UI indica el motivo real en vez de “Ocurrió un error en el
  servidor”.
