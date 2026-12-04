# Rediseño visual de Gestión de residentes

- Fecha: 2026-12-04
- Branch: `feature/kvvvotheOnnen/gestion-residentes-visual/2026-12-04`

## Contexto

El módulo administrativo de solicitudes de nuevos residentes usaba una pantalla
con `Scaffold`, `AppBar`, `Card` y controles propios, visualmente distinta al
resto de módulos administrativos. Se tomó como referencia el módulo de gastos
comunes para unificar el lenguaje visual.

## Cambios realizados

- `gestion_residentes_screen.dart`:
  - Se reemplazó la estructura por `AppShell` + `AppTopBar` + `AppContent` +
    `AppScrollView`.
  - La navegación entre Pendientes e Historial quedó en el menú lateral y en el
    drawer móvil.
  - Se agregó encabezado con `SectionHeader` y `StatusPill` con conteos.
  - El buscador quedó dentro de un `GlassCard`.
  - Las tarjetas de solicitud usan `GlassCard`, iconos y colores por estado, y
    datos secundarios con el mismo formato que el visor de pagos.
  - Los estados de carga, error y vacío usan `AppEmptyState`.
  - El diálogo de detalle se reestilizó con `SectionHeader`, `StatusPill` y
    contenedores con los tokens de color, radios y espaciado del tema.
  - Se agregaron etiquetas legibles para tipo y origen de solicitud, además de
    fechas formateadas.
- `empty_state.dart`:
  - Se agregó el parámetro opcional `actionIcon` (por defecto el icono de
    refrescar) para usar acciones como “Limpiar búsqueda” sin cambiar el
    comportamiento existente.

## Decisiones de diseño

- No se modificó la lógica de negocio, el bloc ni los endpoints.
- No se tocó la pantalla de solicitud pendiente del residente.
- La navegación en móvil queda en el drawer, igual que Gastos Comunes.
- Sin cambios de backend ni migraciones.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 195 pruebas aprobadas.
- Prueba visual manual pendiente en escritorio y móvil.

## Pendientes

- Validación visual manual de la pantalla y el diálogo.
- Push manual de la rama (no realizado por el agente).
