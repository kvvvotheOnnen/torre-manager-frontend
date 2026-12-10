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

## Ajuste posterior: regeneración y fecha por defecto

- El cliente ahora envía `forzar` al endpoint de generación.
- La pantalla abre por defecto en la fecha de hoy y agregó un acceso rápido “Hoy”.
- Si ya existe un reporte para la fecha, muestra “Regenerar reporte” con confirmación; si no existe, “Generar reporte”.
- Se distinguen los mensajes “Reporte generado” y “Reporte regenerado”.
- Test del BLoC verifica que se envíe `forzar=true` al regenerar.
- Verificación: `flutter analyze` sin observaciones y tests del feature aprobados.

## Ajuste posterior: fecha de lectura del informe

- La pantalla admin vuelve a abrir por defecto en **ayer**, el último día completo, porque el informe está pensado para leerse después del cierre del día.
- Se mantiene el botón “Hoy” para pruebas.
- No se modificó la lógica de regeneración ni la descarga.

## Pendientes

- Validar la pantalla con datos reales en staging.
- Configurar S3 de reportes en el backend para que la descarga use el archivo respaldado.
- Revisar si se agrega un botón explícito de regeneración (`forzar`) o una vista de historial más amplia.

## Ajuste posterior: fechas pasadas solo recuperan el original

- La pantalla ahora distingue entre hoy y fechas pasadas:
  - **Hoy**: permite generar o regenerar el reporte.
  - **Fecha pasada con reporte generado**: solo muestra la descarga; no ofrece regeneración.
  - **Fecha pasada sin reporte generado**: muestra “Recuperar reporte”, que busca el PDF original en el respaldo sin reconstruirlo.
- El estado vacío de una fecha pasada explica que debe recuperarse desde el respaldo.
- El BLoC distingue el mensaje “Reporte recuperado” del mensaje “Reporte generado”.
- Verificación: `flutter analyze` sin observaciones y tests del feature de reportes aprobados.
