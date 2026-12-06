# 2026-12-05 - Marketplace: imagen 4:3 en tarjetas

- **Fecha:** 2026-12-05
- **Branch:** `feature/Namish017/s3-imagenes/2026-12-03`
- **Módulo:** Marketplace

## Contexto

Las tarjetas del listado de Marketplace mostraban la imagen del producto en una
proporción 16:9. El usuario pidió mantener el ancho actual de la tarjeta, pero
dar más altura al área de imagen para apreciar mejor el producto.

Se comparó el estado actual con las alternativas 3:2 y 4:3. La opción 4:3 fue la
elegida por dar un aumento de altura de aproximadamente 33% sin cambiar el ancho
ni el contenido de la tarjeta.

## Cambios

- `lib/features/marketplace/presentation/widgets/publicacion_card.dart`
  - Se cambió `AspectRatio(aspectRatio: 16 / 9)` por
    `AspectRatio(aspectRatio: 4 / 3)`.
  - No se modificó el contenido inferior: título, precio, etiquetas, descripción
    ni botón Contactar.
  - No se tocaron el diálogo de detalle, el formulario ni el backend.

## Decisiones

- El listado usa `Wrap` con altura intrínseca, sin `mainAxisExtent`,
  `childAspectRatio` ni altura fija; por eso el cambio no rompe la grilla.
- 4:3 mantiene el ancho de la tarjeta y aumenta el área de imagen de 191 px a
  255 px en una tarjeta de 340 px de ancho.
- El placeholder "Sin imagen" y `BoxFit.cover` se conservan.

## Verificación

- `dart format lib/features/marketplace/presentation/widgets/publicacion_card.dart`:
  1 archivo, 0 cambios.
- `flutter analyze lib/features/marketplace`: sin issues.
- `flutter test test/features/marketplace`: 21 pruebas aprobadas.

## Pendientes

- Validación visual en la app real con productos con y sin imagen.
- No se hizo commit ni push.
