# 2026-12-05 — Control de acceso: selector de hora manual

- **Fecha:** 2026-12-05
- **Branch:** `feature/Namish017/s3-imagenes/2026-12-03`
- **Módulo:** Control de acceso — Nueva visita

## Contexto

El diálogo `Nueva visita` abría el selector de hora de Material en modo esfera.
El usuario pidió que el valor predeterminado sea el reloj en modo entrada
manual, solo para este diálogo.

## Cambios

### `lib/features/control_acceso/presentation/widgets/crear_visita_dialog.dart`

- En `_seleccionarHora` se agregó
  `initialEntryMode: TimePickerEntryMode.input`.
- Se mantiene el formato de hora del dispositivo y el resto del formulario sin
  cambios.
- No se modificó el selector de hora de
  `configuracion_control_acceso_form.dart`.

### `test/features/control_acceso/crear_visita_dialog_test.dart`

- Se agregó una prueba de widget que abre `CrearVisitaDialog`, toca el botón
  `Desde 18:00` y verifica que el selector de hora agregue dos campos de texto
  (hora y minuto) a los que ya tenía el formulario.
- La primera versión comparaba contra un total fijo de 2 campos; se corrigió
  para comparar contra la cantidad existente más 2.

## Decisiones

- El cambio aplica solo a `Nueva visita`, no a la configuración global de
  control de acceso.
- No se personaliza el ancho ni el formato 12/24h: se conserva el
  comportamiento del dispositivo.

## Verificación

- `dart format` sobre el widget y el test: ejecutado.
- `flutter analyze lib/features/control_acceso test/features/control_acceso`:
  **No issues found!**
- `flutter test test/features/control_acceso`: **3 pruebas aprobadas**.

## Pendientes

- Validación visual en la app real con tema oscuro y en móvil.
- No se hizo commit ni push.
