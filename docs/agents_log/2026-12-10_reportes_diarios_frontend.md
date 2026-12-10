# 2026-12-10 - Reportes diarios por proyecto (Frontend)

## Contexto

Se creó la rama `feature/koke/reportes/2026-12-10` a partir de la rama de Martin para agregar el módulo admin de reportes diarios, con selección de fecha, generación y descarga del PDF.

## Cambios realizados

- Nuevo módulo `reportes` en `AppRoutes`, router y mapeo de módulos admin.
- Feature `reportes`:
  - Entidad y DTO de `ReporteDiario`.
  - DataSource, repositorio y casos de uso de listar, generar y descargar.
  - Bloc `ReportesDiariosBloc` con estado de carga, generación y descarga.
  - Pantalla admin con selector de fecha, estado del reporte, generación y descarga.
- La descarga usa el endpoint autenticado y `Printing.sharePdf` para compartir/guardar el PDF.
- Se agregó `ApiClient.getBytes` para descargar el PDF binario.
- Tests del bloc para carga y descarga.

## Decisión de diseño

- La pantalla consume el módulo `reportes` del catálogo backend, por lo que aparece automáticamente en el dashboard admin y respeta capacidades/módulos.
- El PDF no se genera en el cliente: el backend entrega el archivo y el cliente solo lo comparte/descarga.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 307 pruebas aprobadas.
- Se mantiene la base de Martin y sus cambios de PDFs de operaciones.

## Pendientes

- Validar la pantalla con datos reales en staging.
- Configurar S3 de reportes en el backend para que la descarga use el archivo respaldado.
- Revisar si se agrega un botón explícito de regeneración (`forzar`) o una vista de historial más amplia.
