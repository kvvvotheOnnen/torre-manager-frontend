# Marketplace: búsqueda unificada y eliminación de Todas

- **Fecha:** 2026-12-06
- **Branch:** `feature/martin/mejoras-ui/2026-12-05`
- **Módulo:** Marketplace

## Contexto

El administrador seguía viendo la pestaña **Todas** y la barra de búsqueda de
**Operaciones** tenía un comportamiento distinto al de las demás vistas. Se pidió
unificar la búsqueda en todas las pestañas y eliminar **Todas**, dejando
**Disponibles** como entrada del catálogo.

## Cambios

- `marketplace_screen.dart`:
  - La carga inicial usa `MarketplaceSolicitadas()` y ya no solicita `todas: true`.
  - El listener de funciones del administrador tampoco fuerza `todas: true`.
  - Se eliminó el botón/pestaña **Todas**.
  - **Disponibles** queda seleccionada cuando la vista es `catalogo`.
  - El hint de búsqueda es siempre “Buscar por nombre, estado o fecha”.
- `marketplace_bloc.dart`:
  - `publicacionesVisibles` aplica la misma búsqueda local en todas las vistas:
    título, descripción, estado (valor y etiqueta), fecha de operación,
    categoría (valor y etiqueta), condición, precio formateado y precio crudo.
  - Se eliminó la rama de búsqueda exclusiva de Operaciones.
- `marketplace_bloc_test.dart`:
  - Nueva prueba de búsqueda unificada en catálogo por estado, precio y condición.
  - Se mantiene la cobertura de búsqueda en Operaciones.

## Decisiones

- **Operaciones** sigue siendo el lugar para vendidas, retiradas y eliminadas;
  por eso **Todas** ya no aporta una vista necesaria.
- El flag `MarketplaceState.todas` y el evento `FiltroTodasCambiado` se conservan
  por compatibilidad interna, pero ninguna pantalla envía `todas: true`.
- No se modificó el backend ni los permisos.

## Verificación

- `dart format`: 3 archivos revisados, 1 formateado.
- `flutter analyze lib/features/marketplace test/features/marketplace`: sin issues.
- `flutter test test/features/marketplace`: **32 pruebas aprobadas**.
- `flutter test`: **229 pruebas aprobadas**.

## Pendientes

- Validación visual en escritorio y móvil: que **Disponibles** sea la entrada del
  administrador, que **Todas** ya no aparezca y que la búsqueda se comporte igual
  en todas las pestañas.
- Sin commit ni push.
