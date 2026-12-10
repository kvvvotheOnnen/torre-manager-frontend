# 2026-12-09 - Reportes diarios: vista previa parcial (Frontend)

## Contexto

Se alinea el cliente con el nuevo contrato del backend: el reporte oficial de un día lo produce el scheduler y se sirve desde el almacenamiento; el día en curso se consulta mediante una vista previa efímera que no altera el flujo oficial.

## Cambios realizados

- `AppConfig`: nueva ruta `reporteDiarioVistaPreviaPath`.
- Capa de datos:
  - `ReportesRemoteDataSource.previsualizar(fecha)`.
  - `ReportesRepository` / `ReportesRepositoryImpl.previsualizar`.
  - `PrevisualizarReporteDiarioUseCase`.
- BLoC:
  - Evento `VistaPreviaSolicitada`.
  - Al recibir el PDF, se emite `pdfDescargado` con nombre `reporte_parcial_{fecha}.pdf`.
- Pantalla:
  - El día actual muestra "Vista previa (parcial)" en lugar de "Generar/Regenerar".
  - Un día pasado sin reporte mantiene "Recuperar reporte"; con reporte, se descarga desde la tarjeta.
- Router: `reportes` se excluye de `esModuloProximamente` para que solo administrador/superadmin accedan a la pantalla.
- `main.dart`: se inyecta el nuevo caso de uso en el BLoC.

## Decisiones de diseño

- Se reutiliza el flujo existente de `Printing.sharePdf` para entregar la vista previa, sin agregar estado de descarga nuevo.
- La vista previa no modifica la lista de reportes ni crea registros; es solo un artefacto para el administrador.

## Verificación

- `flutter test test/features/reportes`: 4 pruebas aprobadas, incluida la vista previa parcial.
- `flutter analyze` sobre los archivos del feature, router, config y main: sin issues.

## Pendientes

- Validar en dispositivo/web el comportamiento de `sharePdf` para la vista previa.
- Evaluar si en el futuro se requiere descarga directa desde S3 con URL firmada.
