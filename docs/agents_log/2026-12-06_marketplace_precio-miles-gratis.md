# Marketplace: precio con separador de miles y “Gratis”

- **Fecha:** 2026-12-06
- **Branch:** `feature/martin/mejoras-ui/2026-12-05`
- **Módulo:** Marketplace

## Contexto

Se solicitó que el campo **Precio (CLP)** del formulario de publicación formatee automáticamente los miles mientras se escribe. También se pidió reemplazar la ayuda “Puedes dejar 0 si lo regalas” por “Si dejas 0 la publicación mostrará Gratis” y que las publicaciones con precio 0 muestren “Gratis” en la tarjeta y el detalle.

## Cambios

- `lib/core/utils/formato_moneda.dart`
  - Se agregó `formatearMonto(int)` para formatear solo dígitos con puntos de miles.
  - `formatearPrecio` mantiene el símbolo `$` y ahora reutiliza `formatearMonto`.
  - Se agregó `FormateadorPrecio`, un `TextInputFormatter` que:
    - Elimina todo lo que no sea dígito.
    - Agrupa miles con puntos.
    - Quita ceros iniciales sobrantes.
    - Conserva el cursor junto al dígito editado.
- `lib/features/marketplace/presentation/widgets/publicacion_form_dialog.dart`
  - El precio existente se muestra formateado al editar.
  - El campo usa `FormateadorPrecio`.
  - La ayuda ahora dice: “Si dejas 0 la publicación mostrará Gratis.”
  - La validación y el guardado extraen los dígitos y envían el entero, por ejemplo `25.000` → `25000`.
- `lib/features/marketplace/presentation/widgets/precio_publicacion.dart`
  - Nuevo helper que devuelve `Gratis` cuando el precio es 0 y usa `formatearPrecio` en los demás casos.
- `publicacion_card.dart` y `publicacion_detalle_dialog.dart`
  - Usan el helper compartido para mostrar “Gratis” o el precio formateado.

## Decisiones

- El formulario sigue mostrando `0` para que el precio pueda editarse; “Gratis” se muestra en la tarjeta y el detalle de la publicación.
- No se cambió el backend: sigue recibiendo un entero.
- El formato es CLP, sin decimales.

## Verificación

- `dart format`: 8 archivos procesados, sin cambios pendientes.
- `flutter analyze`: **No issues found!**
- `flutter test`: **223 pruebas aprobadas**.
- `git diff --check`: solo aviso preexistente de CRLF en `formato_moneda.dart`.
- Sin commit ni push.

## Pendientes

- Validación visual en la app real: escribir, editar en medio del número, pegar un precio con puntos y guardar.
- Confirmar en tarjeta y modal que un precio 0 se lea como “Gratis”.
