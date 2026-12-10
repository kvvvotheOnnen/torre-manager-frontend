# 2026-12-10 - Aviso de carnet de residente al retirar paquete (Frontend)

## Contexto

Task 23. Rama: `feature/koke/aviso-carnet-retiro-paquete/2026-12-10`.
Al marcar un paquete como retirado, el conserje o administrador debe ver un
aviso que le recuerde pedir el carnet de residente antes de entregarlo.

## Cambios realizados

- Nuevo widget `AvisoCarnetRetiroDialog`
  (`lib/features/paqueteria/presentation/widgets/aviso_carnet_retiro_dialog.dart`)
  con el mensaje "Pídele a la persona que muestre su carnet de residente" y
  acciones "Cancelar" / "Entendido". Expone `mostrar(context)` que devuelve
  `true` solo con "Entendido".
- `PaqueteriaGestionScreen._solicitarRetiro` muestra primero el aviso; si no se
  confirma, se aborta sin abrir el diálogo de nombre ni despachar
  `PaqueteRetirado`.

## Decisiones de diseño

- Flujo: aviso → "Entendido" → nombre de quien retira → retirado. El aviso va
  primero para que el nombre se tome desde el carnet.
- `barrierDismissible: false`: el aviso no se cierra tocando fuera.
- Todos los puntos de entrada ("Marcar retirado" en tarjeta y en detalle) pasan
  por `_solicitarRetiro`, por lo que basta un único punto de integración.
- Sin cambios en backend, BLoC, casos de uso ni endpoint `/retirar`.
- El aviso es un recordatorio operativo, no un control de seguridad: la app no
  verifica el carnet.

## Verificación

- `flutter analyze` sobre paquetería: sin issues.
- `flutter test test/features/paqueteria`: 9 tests OK, incluidos 4 nuevos en
  `aviso_carnet_retiro_dialog_test.dart` (texto visible, Entendido → true,
  Cancelar → false, no se cierra al tocar fuera).

## Pendientes

- Prueba manual en la app con rol conserje y administrador.
- Push de la rama (manual).
- Opcional a futuro: control real de identidad (p. ej. código de retiro
  mostrado por el residente) requeriría cambios en backend.
