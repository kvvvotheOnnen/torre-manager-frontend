# 2026-12-05 · Servicios · Formulario con selector de imagen

## Fecha y rama

- Fecha: 2026-12-05
- Branch: `feature/Namish017/s3-imagenes/2026-12-03`

## Contexto

El formulario para agregar o editar un servicio recomendado tenía la imagen al final, con una miniatura pequeña y un botón separado. El usuario pidió dejarlo con el patrón de "Nueva publicación" de Marketplace: selector de imagen protagonista arriba, vista previa y acciones para cambiarla o quitarla, manteniendo los campos y validaciones existentes. Se mostró un mockup interactivo con las variantes sin/con imagen y el usuario aprobó la propuesta.

## Cambios

### `lib/core/widgets/selector_foto.dart`

- Se agregó `ajuste` (`BoxFit`, por defecto `BoxFit.cover`) para controlar cómo se muestra la imagen.
- Se agregó `fondoDesenfocado` (por defecto `false`). Cuando está activo, el recuadro muestra la misma imagen de fondo con `BoxFit.cover`, desenfoque de 18 px y overlay oscuro; la imagen principal se dibuja con el `ajuste` indicado y un margen interno de 12 px.
- Los valores por defecto conservan el comportamiento usado en Paquetería y Marketplace.
- La imagen de fondo se excluye de semántica y, si falla, no reemplaza el mensaje de error de la imagen principal.

### `lib/features/servicios/presentation/widgets/trabajador_servicio_form_dialog.dart`

- El diálogo ahora tiene ancho máximo 560 px y alto máximo del 90% de la pantalla.
- Título fuera del scroll; contenido con scroll interno y footer fijo con Cancelar/Agregar o Guardar cambios.
- `SelectorFoto` arriba con:
  - `altura: 300`.
  - `ajuste: BoxFit.contain` y `fondoDesenfocado: true` para no recortar folletos verticales.
  - Placeholder "Agregar imagen (opcional)".
  - Botones Cambiar y Quitar; el botón de quitar solo aparece si hay una foto local.
  - `url: widget.inicial?.fotoUrl` para mostrar la imagen actual al editar.
- Se mantienen los campos y validaciones de nombre, empresa, teléfono, tipo y descripción.
- Se agregó una guarda para no seleccionar ni guardar mientras se procesa una imagen; el botón de guardar queda deshabilitado durante la carga.
- Al editar, la imagen actual se conserva si no se elige otra; si se elige una nueva, se puede quitar y vuelve a mostrarse la actual.

### Tests

- `test/core/widgets/selector_foto_test.dart`: nueva prueba de `BoxFit.contain` con fondo desenfocado; verifica que se rendericen dos imágenes (fondo y frente) y que el ajuste por defecto siga siendo `cover`.
- `test/features/servicios/trabajador_servicio_form_dialog_test.dart`: dos pruebas nuevas:
  - El selector de 300 px queda arriba de los campos y se mantiene la estructura del formulario.
  - Los campos obligatorios validan y, al completar nombre, teléfono y tipo, se devuelven los datos.

## Decisiones

- No se cambió el contrato `DatosTrabajador` ni el backend.
- La imagen sigue siendo opcional.
- Se reutilizó `SelectorFoto` en lugar de duplicar el recuadro, agregando opciones que no alteran los usos existentes.
- El fondo desenfocado se usa solo en Servicios para evitar recortes; las tarjetas y el formulario de Marketplace conservan `cover` por defecto.

## Verificación

- `dart format` sobre los cuatro archivos: 2 archivos con cambios de formato.
- `flutter analyze lib/core/widgets/selector_foto.dart lib/features/servicios test/core/widgets/selector_foto_test.dart test/features/servicios`: **No issues found!**
- `flutter test test/core/widgets/selector_foto_test.dart test/features/servicios`: **16 pruebas aprobadas**.
- No se modificó el backend. Sin commit ni push.

## Pendientes

- Validación visual en la app real: formulario en escritorio y móvil, imagen vertical, imagen horizontal y edición con imagen existente.
- Probar la selección real desde la galería y el estado de carga.
- Confirmar que el fondo desenfocado no afecta el rendimiento en equipos de gama baja.
