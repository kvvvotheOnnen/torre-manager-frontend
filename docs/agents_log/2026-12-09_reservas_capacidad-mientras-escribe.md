# 2026-12-09 — Reservas: aviso de capacidad mientras se escribe

- **Fecha:** 2026-12-09
- **Branch:** `feature/koke/dashboard-metricas/2026-12-08`
- **Módulo:** Reservas de espacios comunes

## Contexto

El diálogo de creación de reserva ya limitaba la cantidad de personas a la
capacidad del espacio al enviar el formulario, y el backend rechazaba valores
fuera de rango. Sin embargo, la advertencia solo aparecía después de pulsar
`Enviar solicitud`, por lo que al escribir parecía que el campo aceptaba
cualquier cantidad. El objetivo fue hacer visible el límite durante la
edición del dato.

## Cambios

### `lib/features/reservas/presentation/widgets/reserva_crear_dialog.dart`

- El campo `Cantidad de personas` ahora usa
  `autovalidateMode: AutovalidateMode.onUserInteraction`, mostrando
  `La capacidad máxima es X.` en cuanto se supera el valor.
- Se agregó `FilteringTextInputFormatter.digitsOnly` para bloquear letras y
  símbolos en el teclado, incluyendo web donde `keyboardType` no restringe.
- El máximo permitido se muestra como `helperText` (`Máximo: X personas.`).
- Se mantiene el validador entre 1 y la capacidad real del espacio.
- El texto bajo el campo se simplificó a `La reserva cubre el día completo.`
  para no duplicar la capacidad.

El backend no se modifica: `CrearReservaUseCase` sigue siendo la fuente de
verdad y rechaza con 422 cualquier cantidad fuera de `1..capacidad`.

### `test/features/reservas/reserva_crear_dialog_test.dart`

- Se actualizó la prueba de textos del diálogo (`Máximo: 25 personas.`).
- Se agregó `advierte la capacidad mientras se escribe`: al ingresar `26` en
  un espacio de capacidad 25, el mensaje aparece sin pulsar enviar.
- La prueba de envío con cantidad superior verifica además que no se devuelven
  datos al host.

## Verificación

- `flutter test test/features/reservas/reserva_crear_dialog_test.dart` — 5
  pruebas aprobadas.
- `flutter analyze lib/features/reservas/presentation/widgets/reserva_crear_dialog.dart test/features/reservas/reserva_crear_dialog_test.dart`
  — sin observaciones.

## Pendientes

- Ninguno. El límite duro de envío ya existía y se conserva.
