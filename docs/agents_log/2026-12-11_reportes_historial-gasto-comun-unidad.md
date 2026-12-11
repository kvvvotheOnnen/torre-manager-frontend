# 2026-12-11 - Reportes: historial de gasto común por unidad (vista previa PDF)

- **Branch:** `feature/koke/historial-gc-unidad-pdf/2026-12-11` (desde `dev`).

## Contexto
Nueva subcategoría «Historial por unidad» en Reportes: el administrador elige una unidad y un rango de hasta 36 meses y descarga un PDF generado en el momento. El PDF no se guarda.

## Cambios
**Dominio:**
- Entidad `UnidadReporte`.
- Casos de uso `ListarUnidadesReporteUseCase` y `GenerarHistorialGastoComunUnidadUseCase`. Este valida el rango en el cliente (orden, meses futuros y tope de 36 meses) antes de llamar al servidor.
- `ReportesRepository`: `listarUnidadesGastoComun` e `historialGastoComunUnidad`.

**Datos:**
- `UnidadReporteDto`.
- Métodos del datasource: el PDF se pide en bytes.
- Rutas en `AppConfig`.
- `ReportesRepositoryImpl._failureDesde` ahora decodifica el JSON de error que llega en bytes en las descargas. Antes, el mensaje de un 422 se perdía en todas las descargas de reportes.

**Presentación:**
- `HistorialGastoComunUnidadBloc`, global en `main.dart`. Las unidades se recargan cada vez que se abre la vista, porque el proyecto activo pudo cambiar.
- `HistorialGastoComunUnidadView`:
  - buscador de unidad (`Autocomplete`);
  - atajos de 12, 24 y 36 meses;
  - selectores «Desde» y «Hasta», que solo ofrecen los últimos 36 meses;
  - botón «Generar vista previa», que abre el PDF con `Printing.sharePdf`, igual que el resto de los reportes.
- Nueva sección `historialUnidad` en `ReportesDiariosScreen`.

**Tests:**
- `historial_gasto_comun_unidad_test.dart` (8): validación del rango, bloc (éxito y error), decodificación del error en bytes, DTO y widget.
- `reportes_screen_test.dart` recorre la nueva sección.
- Los fakes del repositorio se actualizaron.

## Verificación
- `flutter analyze`: sin problemas.
- `flutter test`: todo pasa.

## Pendientes
- Probarlo manualmente en dev.
