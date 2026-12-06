# 2026-12-05 - Marketplace: tarjetas de alto uniforme

- **Fecha:** 2026-12-05
- **Branch:** `feature/Namish017/s3-imagenes/2026-12-03`
- **Módulo:** Marketplace

## Contexto

Las tarjetas del listado de Marketplace tenían altura variable: el título, la
descripción, la ausencia de acciones o la presencia de botones de moderación
cambiaban el alto de cada tarjeta. El usuario pidió que todas tuvieran el mismo
tamaño, que el contenido extra no las agrandara y que el texto sobrante se
cortara con puntos suspensivos, dejando el detalle completo al tocar la tarjeta.

Se preparó el mockup `preview/marketplace-tarjetas-fijas.html` (fuera de los
repositorios) con la comparación "Antes / Propuesta". El usuario aprobó la
primera propuesta: tarjetas de 540 px para un ancho de 360 px, título a 2 líneas,
descripción a 3 líneas y acciones ancladas abajo.

Después pidió reducir el hueco vacío que quedaba entre la descripción corta y el
botón. Se preparó el mockup `preview/marketplace-tarjetas-compactas.html` con dos
ejemplos comparativos, toggle de imagen y detalle al hacer clic. La propuesta
aprobada reduce el contenido a 225 px, deja la descripción en 2 líneas y
distribuye el espacio sobrante entre los bloques.

## Cambios

- `lib/features/marketplace/presentation/screens/marketplace_screen.dart`
  - La constante `_altoContenidoTarjeta` pasó de `270.0` a `225.0`.
  - Cada tarjeta se envuelve en un `SizedBox` con
    `altoTarjeta = ancho * 3 / 4 + _altoContenidoTarjeta`. A 360 px de ancho, la
    tarjeta mide 495 px y conserva la imagen 4:3.
- `lib/features/marketplace/presentation/widgets/publicacion_card.dart`
  - El contenido usa `MainAxisAlignment.spaceBetween` para repartir el espacio
    sobrante y evitar una banda vacía antes del botón.
  - Se quitó el `Expanded` interno que rodeaba la descripción; ahora la columna
    de contenido se dimensiona según su texto.
  - El título mantiene 2 líneas con elipsis y la descripción queda en 2 líneas
    con elipsis.
  - Si existe motivo de eliminación, la descripción baja a 1 línea y el motivo a
    1, sin alterar el alto.
  - Se redujo a 4 px el espacio entre las etiquetas y la descripción, necesario
    para que el contenido máximo entre sin overflow.
  - Las acciones se mantienen en un área fija de 48 px alineada abajo. Cubre
    Contactar, editar/eliminar y aprobar/rechazar.
  - Se conserva el `InkWell` que abre el detalle al tocar cualquier parte de la
    tarjeta. No se agregó un botón "Ver más".
- `test/features/marketplace/publicacion_card_test.dart`
  - Verifica que dos tarjetas con contenido muy distinto midan 495 px.
  - Verifica título a 2 líneas y descripción a 2 con `TextOverflow.ellipsis`.
  - Verifica que tocar la tarjeta dispare `onAbrir` y que no haya overflow.
  - Verifica que el motivo de eliminación no cambie el alto.

## Decisiones

- Se mantiene la imagen 4:3 y el ancho de la tarjeta; solo se reduce el alto del
  contenido. En pantallas con distinto número de columnas, el alto se recalcula
  para todas las tarjetas de esa vista.
- La descripción baja de 3 a 2 líneas para acercar las acciones y reducir el
  hueco. El texto completo sigue disponible en el detalle.
- `spaceBetween` distribuye el sobrante entre título, precio, etiquetas,
  descripción y acciones; el botón queda siempre abajo.
- Se reserva el espacio de las acciones aunque una tarjeta no las tenga, para
  que todas queden alineadas.
- No hubo cambios de backend, permisos ni datos.

## Verificación

- `dart format` sobre la pantalla, la tarjeta y el test: 3 archivos, 0 cambios.
- `flutter analyze lib/features/marketplace test/features/marketplace`:
  **No issues found!** (6.3 s).
- `flutter test test/features/marketplace`: **26 pruebas aprobadas**.
- El mockup se revisó en navegador con los ejemplos de descripción corta y
  larga, el toggle "Sin imagen / Con foto" y la apertura del detalle.
- `git diff --check`: solo avisos preexistentes de CRLF.

## Pendientes

- Validación visual en la app real en escritorio y móvil, con publicaciones
  propias, de otros usuarios y pendientes de aprobación.
- Revisar el comportamiento con escalado de texto grande; la altura del
  contenido es fija.
- No se hizo commit ni push.
