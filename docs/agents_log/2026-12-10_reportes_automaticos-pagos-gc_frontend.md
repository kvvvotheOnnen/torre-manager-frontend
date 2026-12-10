# 2026-12-10 · Reportes · Reportes guardados de pagos de gastos comunes (frontend)

- **Branch:** `feature/koke/reportes-automaticos-pagos-gc/2026-12-10` (desde `dev`)
- **Task:** 31

## Contexto
El backend ahora guarda cada noche PDF diarios y mensuales de pagos de gastos comunes. La app debe listarlos para descargarlos.

## Cambios
- **Capas nuevas**
  - Entidad `ReportePagosGuardado` (`TipoReportePagos` diario o mensual) y su DTO.
  - Métodos `listarPagosGuardados` y `descargarPagoGuardado` en el DataSource y el repositorio.
  - Casos de uso `ListarReportesPagosGuardadosUseCase` y `DescargarReportePagosGuardadoUseCase`.
  - Rutas nuevas en `AppConfig`.
- **Bloc:** eventos `PagosGuardadosSolicitados` y `PagoGuardadoDescargado`. El estado agrega `pagosGuardados`, `cargandoGuardados`, `guardadosCargados` y `descargandoGuardado`. La descarga reutiliza `pdfDescargado` y `Printing.sharePdf`.
- **Vista:** la subcategoría "Pagos de gastos comunes" suma la sección "Reportes guardados":
  - filtro Mensuales/Diarios y botón para actualizar;
  - tarjetas con etiqueta, tamaño, fecha y botón de descarga;
  - un estado vacío que explica cuándo se generan.

## Verificación
- `flutter analyze`: sin issues.
- `flutter test`: 335 tests OK. Los nuevos cubren el bloc (listar y descargar), el DTO y la etiqueta, y el widget muestra la sección.

## Pendientes
- Prueba manual en la app.
