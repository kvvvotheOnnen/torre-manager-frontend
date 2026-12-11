# 2026-12-10 — Solicitudes de residente: sección Reportes PDF (frontend)

- **Branch:** `feature/koke/historial-solicitudes-residente/2026-12-10`, creada desde `feature/koke/historial-cambio-unidad/2026-12-10`.

## Contexto

Se agrega la sección **Reportes PDF** a Gestión de residentes. Consume `/api/admin/solicitudes-residentes/historial-pdf` y permite:
- Generar la vista previa en PDF de hoy.
- Recuperar un día o un mes pasado.
- Listar y descargar los PDF diarios y mensuales.

Los PDF los arma el backend e incluyen 4 gráficos. Los ven el administrador y el conserje.

## Cambios

- **Capas nuevas** en `lib/features/solicitudes_residente`, copiadas del historial de cambio de unidad:
  - Entidad, DTO, datasource, repositorio, 4 casos de uso, bloc y vista.
  - Todo lleva el prefijo `HistorialPdfSolicitudes*` / `historial_pdf_solicitudes_*`, porque el módulo ya tenía nombres de «historial». Antes de escribir se verificó que ningún archivo destino existiera.
- **`VistaSolicitudes.reportesPdf`** e ítem «Reportes PDF» en el panel.
  - En `_Contenido`, esa vista muestra `AppContent` → `AppScrollView` con su `SectionHeader` y la vista, sin buscador.
  - El pull-to-refresh recarga el listado.
  - La vista es un `Column` sin título propio, para no tener una lista dentro de otra.
  - El bloc de solicitudes solo carga datos al entrar a «Historial», así que esta vista no dispara cargas innecesarias.
- **Bloc global** en `main.dart`, que se limpia en login y logout.
- **Rutas:** nuevas en `AppConfig`.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 368 tests OK. Los tests nuevos cubren DTO, bloc y la vista montada dentro de un `ListView`.

## Pendientes

- Prueba manual como administrador y como conserje contra el backend de la rama homónima.
- Hay cuatro historiales con el mismo patrón. Conviene extraer una base común.
