# 2026-12-10 - Solicitud de unidad adicional por un propietario (Frontend)

## Contexto

Task 29. Rama: `feature/koke/alternar-proyecto-dashboard/2026-12-10`.
Pantalla para que un propietario solicite otra unidad, consumiendo los nuevos
endpoints `solicitudes-unidad` del backend.

## Cambios realizados

- Nueva feature `lib/features/solicitar_unidad/` (Clean Architecture):
  - Domain: entidad `SolicitudUnidad`, repositorio abstracto y casos de uso
    (`ListarProyectosSolicitudUnidad`, `ListarUnidadesDisponibles`,
    `EnviarSolicitudUnidad`).
  - Data: `SolicitarUnidadRemoteDataSource` (vía `ApiClient`),
    `SolicitudUnidadDTO` y repositorio. Reutiliza `ProyectoRegistro`,
    `UnidadRegistro` y sus DTO del registro de residentes.
  - Presentation: `SolicitarUnidadBloc` y `SolicitarUnidadScreen` (tipo,
    proyecto, unidad disponible, envío, confirmación y "Tus solicitudes").
- Ruta `/residente/solicitar-unidad`, entrada en `funcion_rutas.dart`, ícono
  `add_home` y wiring en `main.dart`.
- `OrigenSolicitud.propietario` con etiqueta "Propietario registrado" en
  Gestión de residentes.

## Decisiones de diseño

- La tarjeta llega desde el catálogo `GET /api/dashboard/funciones`; no se
  hardcodea por rol.
- Las unidades se recargan al cambiar proyecto o tipo, porque la
  disponibilidad depende del tipo pedido. Cambiar el tipo limpia la unidad.
- Aviso fijo: "¿No ves la unidad? Contacta al administrador para que la
  libere".

## Verificación

- `test/features/solicitar_unidad/presentation/bloc/solicitar_unidad_bloc_test.dart`
  (3 casos).
- `flutter analyze`: sin observaciones. `flutter test`: 327 tests OK.

## Ajuste de estilo (misma fecha)

- La pantalla usa `ShellFunciones`, así que muestra el panel lateral y la
  barra superior como el resto de los módulos del residente. Recibe el
  `Usuario` desde la ruta y pide el catálogo de funciones al abrirse.
- Se reemplazó el layout plano por los componentes compartidos: `AppContent`,
  `AppScrollView`, `SectionHeader`, `GlassCard`, `StatusPill` y
  `AppEmptyState` (sin proyectos disponibles).
- "Tus solicitudes" usa tarjetas con ícono y estado de color (pendiente,
  aprobada, rechazada), al estilo de Gastos comunes.

## Pendientes

- Prueba manual en la app.
- Tras la aprobación, el nuevo proyecto aparece en el selector cuando se
  vuelve a resolver el tenant (nuevo inicio de sesión o recarga).
- Push de la rama (manual).
