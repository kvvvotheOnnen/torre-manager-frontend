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
