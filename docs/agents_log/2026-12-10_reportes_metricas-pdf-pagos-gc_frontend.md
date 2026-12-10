# 2026-12-10 · Reportes · Descargar o vista previa del reporte de pagos (frontend)

- **Branch:** `feature/koke/metricas-reporte-pagos-gc/2026-12-10` (desde `dev`)
- **Task:** 32

## Contexto
El reporte mensual de pagos sigue ahora la lógica del reporte diario de operaciones. Un mes cerrado solo se recupera desde el PDF guardado. El mes en curso solo tiene vista previa parcial.

## Cambios
- En la tarjeta de la subcategoría "Pagos de gastos comunes", el botón cambia según el período elegido:
  - **mes en curso** (el primero de la lista): "Vista previa (parcial)";
  - **mes cerrado:** "Descargar reporte".
- La ayuda bajo el selector indica si el período está "en curso" o "cerrado".
- El evento `PagosGastoComunExportados` recibe `parcial`. La vista previa se nombra `pagos-gastos-comunes-AAAA-MM-parcial.pdf`.
- Un 404 del backend muestra su mensaje: "No existe un reporte guardado para este período".

## Verificación
- `flutter analyze`: sin issues.
- `flutter test`: 336 tests OK. Se ajustaron el test de pantalla (con los dos casos del botón) y el del bloc (nombre del parcial).

## Pendientes
- Prueba manual en la app tras desplegar en staging.
