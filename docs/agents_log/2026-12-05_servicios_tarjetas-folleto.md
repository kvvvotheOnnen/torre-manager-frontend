# 2026-12-05 - Servicios recomendados: tarjetas tipo folleto

- Fecha: 2026-12-05
- Branch: `feature/Namish017/s3-imagenes/2026-12-03`
- Módulo: Servicios recomendados

## Contexto

Las tarjetas de servicios usaban una miniatura de 16:9 con `BoxFit.cover`. Los folletos promocionales verticales se recortaban y perdían información; los horizontales tampoco tenían un encuadre adecuado.

Se revisó un mockup interactivo con las alternativas 16:9, 1:1, 3:4 y 4:5. El usuario eligió primero **3:4** y luego ajustó la decisión final a **1:1**.

## Cambios

Archivo modificado: `lib/features/servicios/presentation/widgets/trabajador_servicio_card.dart`.

- Se agregó `import 'dart:ui' show ImageFilter;`.
- El área de imagen pasó de `AspectRatio(16 / 9)` a `AspectRatio(1)` (1:1).
- `_Imagen` ahora usa un `Stack` con:
  - La misma foto como fondo en `BoxFit.cover`, desenfocada con `ImageFilter.blur` y recortada con `ClipRect`.
  - Una capa oscura (`Color(0x73000000)`) para dar contraste.
  - El folleto completo al frente con `BoxFit.contain`, padding de 10 px y `FilterQuality.medium`.
- Se mantuvieron el placeholder `Sin imagen`, el estado de carga y el manejo de errores.
- No se modificaron el nombre, empresa, tipo, teléfono, descripción, acciones, grilla 3/2/1 ni el radio de `GlassCard`.
- No se tocaron el diálogo de detalle, el formulario de alta/edición ni el backend.

## Decisión

Se eligió finalmente 1:1 tras comparar el mockup: da más presencia al folleto sin alargar demasiado la tarjeta. El fondo desenfocado con la misma imagen evita franjas vacías cuando el folleto no llena el área, sin recortar el contenido promocional.

## Verificación

- `dart format lib/features/servicios/presentation/widgets/trabajador_servicio_card.dart`: ejecutado.
- `flutter analyze lib/features/servicios`: **No issues found!**.
- `flutter test test/features/servicios`: **9 pruebas aprobadas**.
- No se hizo commit ni push.

## Pendientes

- Validación visual en la app real con folletos verticales y al menos uno horizontal.
- Revisar el costo del desenfoque en equipos de gama baja; si afecta el desplazamiento, se puede reemplazar por un overlay sin blur manteniendo el mismo encuadre.
- Los mockups quedaron en `preview/`, fuera de los repositorios Git.
