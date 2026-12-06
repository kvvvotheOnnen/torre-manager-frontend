# Marketplace: pestaña Operaciones

- **Fecha:** 2026-12-06
- **Branch:** `feature/martin/mejoras-ui/2026-12-05`
- **Alcance:** frontend Flutter únicamente.

## Contexto

Se reemplaza la pestaña administrativa "Eliminadas" por "Operaciones". La nueva
vista lista las publicaciones del proyecto en estados finales (vendida,
retirada y eliminada), incluidas las del propio administrador, y abre el
detalle existente al tocar una fila. El listado es compacto: sin imagen ni
descripción.

## Cambios realizados

- Entidad `PublicacionMarketplace`: se agrega `actualizadoEn` y el getter
  `fechaOperacion`, que prioriza la fecha informada por la API y cae a
  `vendidoEn ?? eliminadoEn ?? creadoEn`.
- DTO: parsea `fecha_operacion` y `actualizado_en` con el helper de fechas
  existente.
- Data source, repositorio de dominio, implementación y caso de uso
  `ListarOperacionesMarketplaceUseCase` para `GET /marketplace/operaciones`.
- BLoC: `MarketplaceVista.operaciones` reemplaza a `eliminadas`; carga y
  refresca la vista con el nuevo caso de uso y su búsqueda local filtra por
  título, estado, fecha, categoría y precio.
- Pantalla: botón "Operaciones" para quienes pueden gestionar, hint de búsqueda
  "Buscar por nombre, estado o fecha" y listado compacto responsive.
- Widget `OperacionPublicacionTile`: fila sin imagen ni descripción, con
  estado, fecha de operación, categoría, precio y motivo truncado cuando
  corresponde.

## Decisiones de diseño

- Se conservó la fecha `fecha_operacion` enviada por el backend como valor
  principal y el fallback solicitado para compatibilidad con respuestas
  antiguas.
- La vista Operaciones no excluye publicaciones propias (a diferencia del
  catálogo) y no aplica filtro de estado en la API: el backend entrega los
  estados finales.
- La fila usa `LayoutBuilder`: metadatos en una fila en anchos amplios y en
  `Wrap` en móvil, para evitar desbordes.

## Verificación

- `dart format` sobre los archivos modificados.
- `flutter analyze lib test`: sin observaciones.
- `flutter test`: 228 pruebas exitosas.

## Pendientes

- El backend de `GET /marketplace/operaciones` se implementa en otra tarea.
- No se realizaron commit ni push.
