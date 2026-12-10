# 2026-12-10 · Reportes · PDF mensual de pagos de gastos comunes (frontend)

- **Branch:** `feature/koke/reporte-pagos-gastos-comunes/2026-12-10` (desde `dev`)
- **Task:** 30

## Contexto
Exportar desde Reportes un PDF con los pagos de gasto común de un mes, según el día de corte del proyecto (backend: `GET /api/admin/reportes/gastos-comunes/{AAAA-MM}/pdf`).

## Cambios
- **Reportes**
  - `AppConfig.reportePagosGastoComunPath`, método `exportarPagosGastoComun` en DataSource y repositorio, caso de uso `ExportarPagosGastoComunUseCase`.
  - Bloc: evento `PagosGastoComunExportados(mes)` y estado `exportandoPagos`; reutiliza `pdfDescargado`/`nombrePdf`, así la pantalla comparte con `Printing.sharePdf`.
  - Pantalla: tarjeta "Pagos de gastos comunes" con selector de período (últimos 24 meses desde el período en curso), ayuda con el rango según el día de corte y botón "Exportar PDF".
- **Gastos comunes**
  - `diaCorte` (por defecto 27) en entidad, DTO, DataSource, repositorio, caso de uso de guardado y evento del bloc.
  - Campo "Día de corte del período" (1 a 28) en la configuración.

## Decisiones
- El rango mostrado es una ayuda; el PDF usa el rango calculado en el backend.
- La tarjeta lee el día de corte desde el `ConfiguracionGastoComunBloc` global y lo pide si aún no está cargado.

## Verificación
- `flutter analyze`: sin issues.
- `flutter test`: 331 tests OK (nuevos: exportación OK y con error en el bloc; DTO con y sin `dia_corte`).

## Pendientes
- Prueba manual en la app.

## Ajuste: subcategorías en Reportes
- **Motivo:** con la tarjeta de pagos en la misma pantalla, el reporte diario parecía haber perdido su opción de generar. En realidad, la pantalla abre en la fecha de ayer y oculta el botón si ese día ya tiene PDF, que es el comportamiento definido el 09/12.
- **Cambio:** Reportes tiene ahora subcategorías en el panel lateral ("Reporte diario" y "Pagos de gastos comunes"). Sigue el patrón de Gastos comunes: `enum` de secciones, `setState` y `extras` en `seccionesAdmin`, sin rutas nuevas.
- **Vista de pagos:** se movió a `widgets/pagos_gasto_comun_reporte_view.dart`.
- **Selector de período:** usa `isExpanded` porque desbordaba con nombres de mes largos.
- **Verificación:** nuevo widget test `reportes_screen_test.dart`; `flutter analyze` sin issues; 332 tests OK.
