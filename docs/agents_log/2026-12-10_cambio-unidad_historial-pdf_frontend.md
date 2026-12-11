# 2026-12-10 — Cambio de unidad: sección Reportes PDF (frontend)

- **Branch:** `feature/koke/historial-cambio-unidad/2026-12-10`, creada desde `feature/koke/historial-quincho/2026-12-10`.

## Contexto

Se agrega la sección **Reportes PDF** al módulo de cambio de unidad de residente. Consume `/api/admin/cambio-unidad/historial-pdf` y permite:
- Generar la vista previa en PDF de hoy.
- Recuperar un día o un mes pasado.
- Listar y descargar los PDF diarios y mensuales.

Los PDF los arma el backend e incluyen 4 gráficos.

## Cambios

- **Capas nuevas** en `lib/features/cambio_unidad_residente`, copiadas del historial del quincho:
  - Entidad, DTO, datasource, repositorio y 4 casos de uso.
  - `HistorialCambioUnidadBloc`, global en `main.dart`, que se limpia en login y logout.
  - El caso de uso de listado se llama `ListarHistorialPdfCambioUnidadUseCase`, porque `ListarHistorialCambioUnidadUseCase` ya existía para el «Historial de cambios».
- **`HistorialCambioUnidadView`:** es un `Column` sin título propio, porque la pantalla ya lo pone dentro de su `AppScrollView` con el `SectionHeader`. Así se evita el bug de pantalla vacía que tuvo el quincho.
- **`cambio_unidad_residente_screen.dart`:**
  - Nuevo ítem del panel «Reportes PDF» (`SeccionCambioUnidad.reportesPdf`), con su título y subtítulo.
  - Sin buscador en esa sección.
  - El pull-to-refresh recarga el listado.
- **Rutas:** nuevas en `AppConfig`.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 362 tests OK. Los tests nuevos montan la vista dentro de un `ListView`, como en la pantalla real.

## Pendientes

- Prueba manual como administrador contra el backend de la rama homónima.
- Hay tres historiales con el mismo patrón. Conviene extraer una base común.
