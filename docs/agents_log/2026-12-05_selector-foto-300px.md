# 2026-12-05 - Selector de foto reutilizable y vista previa de 300 px

- Fecha: 2026-12-05
- Branch: feature/Namish017/s3-imagenes/2026-12-03
- Contexto: conservar el selector de imagen del registro de paquetería como estándar reutilizable y ampliar su vista previa, elegida por el usuario en 300 px.

## Cambios realizados

- Nuevo `lib/core/widgets/selector_foto.dart`:
  - Widget público `SelectorFoto`, independiente de los modelos de cada feature.
  - Acepta `Uint8List? bytes` para imágenes locales o `String? url` para imágenes existentes.
  - Alto configurable; por defecto 300 px.
  - Mantiene el recuadro clicable, el icono y el texto "Agregar foto (opcional)" cuando está vacío.
  - Con imagen muestra `BoxFit.cover`, `errorBuilder`, el botón "Cambiar" y el botón para quitar.
  - Overlay compacto de 44 px para no tapar la imagen, con tooltip en el botón de quitar.
  - Permite deshabilitar la interacción con `habilitado` y ocultar el botón de quitar si no se pasa `onQuitar`.
- `lib/features/paqueteria/presentation/screens/paqueteria_gestion_screen.dart`:
  - Se eliminó el widget privado `_VistaPreviaFoto`.
  - El formulario usa `SelectorFoto` con `altura: 300`.
  - Se conserva el orden título → vista previa → datos del paquete y el resto del comportamiento del registro.
- `test/core/widgets/selector_foto_test.dart`:
  - Pruebas del estado vacío, la llamada a seleccionar, el estado con imagen, los callbacks de cambiar/quitar y la altura personalizada.

## Decisiones

- El alto de 300 px fue elegido explícitamente por el usuario en el mockup interactivo.
- El widget compartido acepta bytes o URL para cubrir tanto una foto recién elegida como una imagen ya guardada.
- No se migró marketplace en este cambio: su formulario maneja URL remota y estado de carga, por lo que queda como siguiente adopción del widget.
- No se modificó el backend: el campo sigue llamándose `descripcion` internamente.

## Verificación

- `dart format` sobre los tres archivos: 3 archivos formateados, 0 cambios pendientes.
- `flutter analyze lib/core/widgets/selector_foto.dart lib/features/paqueteria test/core/widgets/selector_foto_test.dart`: "No issues found!".
- `flutter test test/core/widgets/selector_foto_test.dart test/features/paqueteria/paqueteria_bloc_test.dart`: 4 pruebas pasaron.
- El mockup interactivo confirma la proporción de la vista previa a 300 px; la prueba manual dentro de la app queda pendiente.

## Pendientes

- Migrar el formulario de marketplace a `SelectorFoto` y validar el caso de URL remota con estado de carga.
- Evaluar la migración en servicios y comunicados.
- Probar en móvil: el preview de 300 px ocupa más pantalla, aunque el diálogo mantiene scroll.
