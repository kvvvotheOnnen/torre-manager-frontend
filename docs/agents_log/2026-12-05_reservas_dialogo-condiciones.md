# 2026-12-05 — Reservas: diálogo de creación y condiciones

- **Fecha:** 2026-12-05
- **Branch:** `feature/Namish017/s3-imagenes/2026-12-03`
- **Módulo:** Reservas de espacios comunes

## Contexto

El diálogo para solicitar una reserva mostraba la capacidad máxima bajo el
título, obligaba a elegir unidad incluso cuando el usuario tenía una sola,
incluía un visor de términos y condiciones en PDF y no validaba la aceptación
como un campo obligatorio del formulario.

El backend no se modifica. La cantidad máxima permitida sigue siendo la
capacidad configurada para cada espacio reservable; para el Quincho actual es
25 personas. No se hardcodea un tope de 50: si un espacio se configura con esa
capacidad, el diálogo la mostrará automáticamente.

## Cambios

### `lib/features/reservas/presentation/widgets/reserva_crear_dialog.dart`

- Se autoselecciona la unidad cuando el usuario tiene exactamente una.
- Con varias unidades se mantiene el dropdown obligatorio y el mensaje
  `Selecciona una unidad.` cuando no se elige ninguna.
- Se eliminó el subtítulo de capacidad bajo el título `Reservar …`.
- El texto `La reserva cubre el día completo. Capacidad máxima: X personas.`
  se muestra debajo del campo `Cantidad de personas`, usando la capacidad real
  del espacio.
- La cantidad sigue siendo obligatoria, entera y limitada entre 1 y la
  capacidad del espacio.
- El checkbox ahora dice `Acepto las condiciones de reserva.` y se valida con
  un `FormField<bool>`, mostrando el error bajo el control.
- Se eliminaron el enlace `Leer términos y condiciones`, el visor PDF y el
  parámetro `terminos` del diálogo.
- Se mantiene `aceptaTerminos` en `DatosNuevaReserva` porque el backend sigue
  exigiendo `acepta_terminos`.
- Responsable y motivo siguen siendo obligatorios.

### `lib/features/reservas/presentation/screens/reservas_screen.dart`

- Se dejó de enviar `terminos` al abrir `ReservaCrearDialog`.
- El resto del flujo de creación de reservas no cambió.

### `test/features/reservas/reserva_crear_dialog_test.dart`

Se agregaron cuatro pruebas de widget:

1. Autoselección de la única unidad, texto de capacidad, nuevo checkbox y
   envío correcto de los datos.
2. Varias unidades: no se autoselecciona y se exige elegir una.
3. Cantidad superior a la capacidad: muestra `La capacidad máxima es 25.`.
4. Aceptación obligatoria: muestra el error y no devuelve datos.

Durante la primera ejecución, Flutter lanzó un assertion porque el
`CheckboxListTile` estaba dentro de un `Container` con color y borde. Se
reemplazó por un `Material` con `shape` y borde, conservando el ripple y el
estado de error.

## Decisiones

- No se modifica el backend ni el tope global del proyecto.
- La fuente de verdad del máximo es `espacio.capacidad`.
- El diálogo conserva `aceptaTerminos` para cumplir el contrato del backend,
  aunque ya no muestre el documento de términos.
- La unidad se autoselecciona solo cuando no hay ambigüedad.

## Verificación

- `dart format` sobre diálogo, pantalla y test: sin cambios pendientes.
- `flutter analyze lib/features/reservas test/features/reservas`:
  **No issues found!**
- `flutter test test/features/reservas`: **13 pruebas aprobadas**.

## Pendientes

- Validación visual en la app real con un usuario de una unidad, un usuario de
  varias unidades y el Quincho de capacidad 25.
- No se hizo commit ni push.
