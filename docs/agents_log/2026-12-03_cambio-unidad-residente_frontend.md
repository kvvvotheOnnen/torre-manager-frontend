# Frontend - Cambio de unidad de residente y liberación de unidades

- **Fecha:** 2026-12-03
- **Branch:** `feature/koke/cambio-unidad-residente/2026-12-03`
- **Contexto:** Implementar la pantalla de administración para mover ocupantes entre unidades y liberar unidades, consumiendo los nuevos endpoints protegidos por el módulo `cambio_unidad_residente`.

## Cambios realizados

- Nueva feature `lib/features/cambio_unidad_residente` con capas de datos, dominio y presentación.
- Entidades `OcupanteVinculado` y `UnidadConOcupantes`.
- DTOs para listar ocupantes y unidades con propietario y ocupantes activos.
- DataSource y repositorio con traducción de errores 403/404/409/422.
- Casos de uso para listar ocupantes, listar unidades, mover residente y liberar unidad.
- `CambioUnidadResidenteBloc` con carga, cambio de sección, movimiento, liberación, refresco y mensajes.
- Pantalla `CambioUnidadResidenteScreen`:
  - Secciones “Cambiar unidad” y “Liberar unidad”.
  - Búsqueda local por nombre, RUT, correo, unidad y agrupación.
  - Diálogo de destino con `BuscadorUnidad`, mostrando disponibilidad y propietario.
  - Confirmación de liberación indicando que no se eliminan cuentas ni membresías.
- Ruta `AppRoutes.cambioUnidadResidente` declarada antes de la ruta genérica de módulos y protegida para administrador/superadmin.
- Endpoints agregados a `AppConfig`; repositorio, casos de uso y bloc inicializados en `main.dart`.

## Decisiones de diseño

- La acción de mover opera sobre un vínculo de ocupación específico.
- Las unidades de destino mostradas son las que no tienen ocupantes activos.
- La liberación conserva al propietario y no modifica membresías.
- La búsqueda se resuelve en cliente sobre los listados cargados.
- No se modificó el flujo de residentes ni el catálogo de módulos.

## Rediseño visual posterior

- La pantalla se alineó con el shell de Gastos Comunes:
  - `AppShell` con barra lateral, secciones de navegación y drawer móvil.
  - `AppTopBar` con avatar, rol, volver al panel, notificaciones, tema y logout.
  - `AppContent` + `AppScrollView` + `SectionHeader` + `StatusPill`.
  - Tarjetas `GlassCard` en lugar de tarjetas Material genéricas.
- Las secciones “Cambiar unidad” y “Liberar unidad” ahora viven en la barra lateral, no en un selector interno.
- Grilla responsive de tarjetas de ocupantes y unidades.
- Diálogos con desenfoque previo del campo de búsqueda.
- Feedback háptico ligero al mostrar mensajes.
- Placeholders con `orPlaceholder` para nombres, RUT y correo.
- Verificación posterior: `flutter analyze` sin issues; `flutter test` 190 tests aprobados.

## Historial de cambios

- Nueva entidad `CambioUnidadHistorial`, DTO, endpoint en `AppConfig`, repositorio y caso de uso.
- El bloc ahora maneja la sección `historial`, carga diferida, estado de error y filtros locales.
- Se agregó “Historial de cambios” a la barra lateral.
- La vista muestra tarjetas por movimiento/liberación, actor, fecha/hora y detalle expandible con residentes, unidades y ocupantes.
- El historial se invalida después de mover o liberar para recargarse al volver a la sección.
- El diálogo de mover informa que las reservas futuras y paquetes pendientes se transferirán automáticamente.
- El detalle del historial muestra las cantidades de reservas futuras y paquetes pendientes reasignados.
- No se modificó la lógica de negocio del módulo.
- Verificación: `flutter analyze` sin issues; `flutter test` 194 tests aprobados.

## Pendientes

- Validación manual en escritorio y móvil del flujo mover/liberar, la barra lateral y el historial.
- Abordar en otra tarea la relación de mascotas con ocupantes en lugar de unidades.
