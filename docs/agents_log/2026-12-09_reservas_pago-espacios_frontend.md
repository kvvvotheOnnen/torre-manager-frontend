# 2026-12-09 — Reservas: pago de espacios comunes (frontend)

- **Fecha:** 2026-12-09
- **Branch:** `feature/koke/reservas-pago-espacios/2026-12-09`
- **Módulo:** Reservas de espacios comunes

## Contexto

El frontend incorpora el cobro de reservas aprobadas: el administrador define
el monto al aprobar, el residente paga por Webpay y el resultado se muestra en
la pantalla existente de pagos. El administrador también puede configurar el
precio de referencia por instalación.

## Cambios

### Modelo y datos

- `EspacioReservable` y su DTO incorporan `precioReferencia`.
- `Reserva` y su DTO incorporan monto, estado de pago, vencimiento, fecha de
  pago, precio de referencia y `puedePagar`.
- `EstadoReserva` agrega `expirada`; se agrega `EstadoPagoReserva`.
- Nuevos casos de uso y métodos de repositorio para actualizar precio de
  referencia e iniciar pago de reserva.
- Nuevas rutas en `AppConfig` y nuevo DTO de pago iniciado.

### BLoC

- Nuevos eventos para pagar una reserva, actualizar precio de referencia y
  consumir la URL de redirección de Webpay.
- El estado expone `redirectUrlPago` y actualiza la lista de espacios al
  guardar un precio de referencia.
- Se inyectan los nuevos casos de uso en `main.dart`.

### Interfaz

- Nuevo diálogo de aprobación con monto en CLP:
  - opción de usar el precio de referencia o modificarlo;
  - alerta si el monto supera el doble del referencia o es menor a la mitad;
  - confirmación adicional obligatoria cuando hay alerta.
- Nueva sección “Precios” en la vista de gestión, visible solo con
  `configurar_precio`, con edición por espacio.
- El detalle y la tarjeta de reserva muestran monto y estado del pago.
- Botón “Pagar reserva” cuando el backend marca `puede_pagar`.
- La pantalla de resultado de Webpay distingue `origen=reserva`, muestra un
  mensaje específico y ofrece volver a reservas.
- La pantalla de reservas refresca al volver del navegador externo.

### Orden y estado visual de reservas

- “Mis reservas” ordena por fecha de creación descendente en el BLoC, con
  respaldo por id, para que la solicitud más reciente quede primero.
- La píldora de estado ahora considera el pago:
  - aprobada con pago pendiente o rechazado: amarillo y “Aprobada con pago
    pendiente”;
  - aprobada y pagada: verde y “Pagada”;
  - aprobada legacy/sin cobro: verde y “Aprobada”.
- Se actualizaron `ReservaCard` y `ReservaDetalleDialog`.
- Se agregaron pruebas del orden en el BLoC y del texto de la tarjeta.

## Verificación

- `flutter test test/features/reservas`: 24 pruebas aprobadas.
- `flutter test`: 279 pruebas aprobadas.
- `flutter analyze`: sin observaciones.

## Pendientes

- Probar el flujo completo con credenciales de integración de Transbank en un
  dispositivo real.
- Definir si el conserje podrá editar el precio de referencia en una tarea
  futura.
