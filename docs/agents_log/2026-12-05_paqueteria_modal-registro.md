# 2026-12-05 - Modal de registro de paquetería

- Fecha: 2026-12-05
- Branch: feature/Namish017/s3-imagenes/2026-12-03
- Contexto: mejorar la ventana "Registrar paquete" para priorizar la foto, mostrar una vista previa y ordenar las etiquetas del formulario.

## Cambios realizados

- `lib/features/paqueteria/presentation/screens/paqueteria_gestion_screen.dart`:
  - El selector de foto se movió al inicio del formulario, antes de los campos de texto.
  - Se reemplazó el botón y la vista previa condicional por el widget `_VistaPreviaFoto`: recuadro siempre visible, clicable y con altura inicial de 160 px (ajustada después a 300 px; ver `2026-12-05_selector-foto-300px.md`).
  - Sin foto muestra un icono y el texto "Agregar foto (opcional)".
  - Con foto muestra la imagen recortada, un botón "Cambiar" y un botón para quitar la selección.
  - Se agregó el callback `onQuitarFoto` para limpiar la foto desde el recuadro.
  - El campo "Descripción *" pasa a llamarse "Título paquete (Breve descripción del paquete) *".
  - El validador del campo pasa a "Ingresa un título para el paquete".
  - Se dejó de mostrar el contador "departamentos cargados" bajo el selector de unidad.
- `lib/core/widgets/buscador_unidad.dart`:
  - Nuevo parámetro `mostrarContador` (por defecto `true`).
  - Con `false`, se oculta el contador verde cuando la lista ya cargó, pero se conserva el mensaje de carga mientras está vacía.
  - Control de acceso mantiene el comportamiento anterior porque no se modificó su llamada.

## Decisiones

- El campo del backend sigue siendo `descripcion`; el cambio es solo de etiqueta visible.
- No se modificó el diálogo "Editar paquete" para mantener el alcance acotado al formulario de registro.
- No se agregó ninguna dependencia nueva; se reutilizó `Image.memory` y `image_picker`.

## Verificación

- `dart format` sobre los dos archivos modificados: sin cambios pendientes.
- `flutter analyze lib/features/paqueteria lib/core/widgets/buscador_unidad.dart`: sin problemas.
- `flutter test test/features/paqueteria/paqueteria_bloc_test.dart`: todas las pruebas pasaron.

## Pendientes

- Probar manualmente el modal en web/móvil: seleccionar imagen, cambiarla, quitarla y registrar el paquete.
- Confirmar que el contador ya no aparece en el formulario y que Control de acceso conserva el suyo.
- Evaluar si el diálogo de edición debe usar la misma etiqueta "Título paquete" por consistencia.
