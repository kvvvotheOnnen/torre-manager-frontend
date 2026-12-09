# 2026-12-09 - Sidebar - Secciones colapsables

## Contexto

En las vistas de módulo, la lista de módulos del sidebar podía ser larga y empujaba las funciones propias del módulo hacia abajo. Se hizo colapsable cada sección del sidebar.

Rama: `feature/koke/gastos-comunes-multas/2026-12-09`

## Cambios realizados

- Nuevo `core/widgets/sidebar_collapse_state.dart`:
  - `ValueNotifier<Set<String>>` con las secciones colapsadas, clave por título.
  - `alternar`, `estaColapsada` y `reset` para tests.
- `core/widgets/app_shell.dart`:
  - Nuevo `_SidebarSection` con cabecera clickeable, chevron animado y semántica de botón expandible.
  - Solo se ocultan los ítems; el título y subtítulo permanecen visibles.
  - `AnimatedSize` con `AppDurations.fast`.
  - Aplica al sidebar de escritorio y al drawer móvil porque ambos usan `_SidebarContent`.
- Todas las secciones parten expandidas y el estado se conserva al navegar entre módulos durante la sesión.

## Decisión de diseño

- Se usó el título de la sección como clave porque dentro de un mismo sidebar los títulos son únicos.
- El estado es en memoria y global al cliente; no se persistió en disco para mantener el cambio acotado.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 298 pruebas aprobadas, incluyendo colapso, independencia entre secciones, persistencia al reconstruir y drawer móvil.

## Pendientes

- Evaluar si se quiere persistir la preferencia entre sesiones con `SharedPreferences`.
