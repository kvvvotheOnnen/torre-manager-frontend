# 2026-12-05 — Servicios recomendados: modal de detalle

## Contexto

El modal de detalle de un servicio mostraba un bloque gigante de "Sin imagen"
cuando el trabajador no tenía fotografía, ocupando casi toda la ventana. En
equipos de escritorio el contenido quedaba relegado y el modal se veía
desproporcionado.

Se acordó ajustar únicamente el modal de detalle, sin modificar las tarjetas
del directorio ni el backend.

## Cambios

Archivo modificado:

- `lib/features/servicios/presentation/widgets/trabajador_servicio_detalle_dialog.dart`

Cambios principales:

- Se reemplazó el layout por un `Dialog` compacto de una columna, con radio
  28, fondo `surface`, `insetPadding` de 16, ancho máximo de 660 px y altura
  máxima del 90% de la pantalla.
- La parte superior es un banner de imagen de 210 px en escritorio y 170 px en
  móvil. Sin foto muestra un placeholder compacto con icono, "Sin imagen" y
  "Este servicio no tiene foto"; no vuelve al bloque gigante anterior.
- Con foto, el folleto se muestra completo con `BoxFit.contain` sobre un fondo
  con la misma foto en `BoxFit.cover`, desenfocado y oscurecido.
- Debajo del banner se mantiene el encabezado compacto con `AvatarBadge`,
  nombre, empresa y chip de tipo; los datos van en una grilla responsive y la
  descripción completa.
- Se conservan las acciones Cerrar, Editar y Eliminar según permisos. Editar y
  Eliminar cierran el diálogo y ejecutan el callback en post-frame.
- La descripción y los datos ya no se truncan dentro del modal.

Archivo de test modificado:

- `test/features/servicios/trabajador_servicio_detalle_dialog_test.dart`

El test cubre el caso sin foto: banner con "Sin imagen" y "Este servicio no
tiene foto", datos completos, acciones visibles y callbacks de Editar/Eliminar.

## Decisiones

- Se acordó un punto intermedio: mantener un espacio de imagen arriba, pero
  acotado al tamaño del modal compacto, en vez del bloque que ocupaba casi toda
  la ventana.
- El modal usa una sola columna para que el contenido mantenga la jerarquía
  compacta tanto con foto como sin ella.
- No se tocaron las tarjetas del directorio ni el backend.

## Verificación

- `dart format` sobre el modal y su test: sin cambios pendientes.
- `flutter analyze lib/features/servicios test/features/servicios`: sin issues.
- `flutter test test/features/servicios`: 10 pruebas aprobadas.

## Pendientes

- Validación visual en la app real con un servicio sin foto y con foto,
  especialmente en móvil.
- No se realizó commit ni push.
