# 2026-12-05 - Marketplace: selector de foto en el modal de publicación

- **Fecha:** 2026-12-05
- **Branch:** `feature/Namish017/s3-imagenes/2026-12-03`
- **Módulo:** Marketplace

## Contexto

El modal "Nueva publicación" mantenía el selector de imagen al final del
formulario, con un recuadro 16:9 y botones separados. Se acordó alinearlo con el
modal "Registrar paquete" de Paquetería: selector grande al inicio, placeholder
visible y acciones de cambiar/quitar sobre la vista previa.

## Cambios

- `lib/features/marketplace/presentation/widgets/publicacion_form_dialog.dart`:
  - Se reutilizó `SelectorFoto` con `altura: 300`, `bytes`, `url`,
    `habilitado`, `onSeleccionar` y `onQuitar`.
  - El selector quedó después del título del diálogo y antes de "Nombre del
    artículo".
  - Se eliminaron la etiqueta "Imagen (opcional)", el widget privado
    `_VistaPreviaImagen` y los botones "Seleccionar imagen"/"Quitar".
  - El diálogo usa `insetPadding: EdgeInsets.all(20)`, `maxWidth: 560` y
    `maxHeight: MediaQuery.sizeOf(context).height * 0.9`, manteniendo scroll
    interno y footer fijo de acciones.
  - `_seleccionarFoto` y `_guardar` ignoran la ejecución mientras
    `_cargandoFoto`; el botón de publicar/guardar queda deshabilitado en ese
    estado.
  - Al quitar una foto local, `_foto` vuelve a `null` y se muestra de nuevo la
    URL de la publicación existente, si la hay.
- `test/features/marketplace/publicacion_form_dialog_test.dart`:
  - Verifica que `SelectorFoto` aparece y que "Agregar foto (opcional)" está
    arriba de "Nombre del artículo".
  - Verifica que ya no aparecen "Imagen (opcional)", "Sin imagen" ni
    "Seleccionar imagen".
  - Cubre la validación al publicar vacío y el guardado sin foto con retorno de
    `DatosPublicacion`.

## Decisiones

- No se permite eliminar una foto ya guardada desde el formulario: el backend
  no expone esa operación. El botón de quitar solo aparece cuando hay una foto
  local seleccionada; al quitarla se recupera la foto actual por URL.
- Se mantuvo el footer de acciones fijo, fuera del scroll, para que "Publicar"
  o "Guardar cambios" sigan visibles aunque el formulario sea alto.
- No se modificó `SelectorFoto`, el BLoC, el datasource, el repositorio,
  `marketplace_screen.dart` ni el backend.
- La imagen sigue siendo opcional y el contrato `DatosPublicacion` no cambió.

## Verificación

- `dart format lib/features/marketplace/presentation/widgets/publicacion_form_dialog.dart test/features/marketplace/publicacion_form_dialog_test.dart`:
  2 archivos formateados, 1 con cambios.
- `flutter analyze lib/features/marketplace lib/core/widgets/selector_foto.dart`:
  "No issues found!" (6.2 s).
- `flutter test test/features/marketplace test/core/widgets/selector_foto_test.dart`:
  27 pruebas aprobadas, "All tests passed!".

## Pendientes

- Validar visualmente en web y móvil: seleccionar, cambiar y quitar una foto;
  publicar con y sin imagen; editar una publicación con foto existente.
- Confirmar que una edición sin foto nueva conserva la imagen anterior en
  backend.
- Revisar el comportamiento del modal en pantallas pequeñas con teclado
  abierto; el scroll y el footer fijo están preparados, pero falta prueba
  manual.
