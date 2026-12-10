# 2026-12-10 - Ocultar tipos de condominio Casas y Mixto en creación (Frontend)

## Contexto

El wizard de creación de proyectos deja de ofrecer los tipos Casas y Mixto.
Solo se pueden crear proyectos de tipo Torres o Edificio. La lectura y edición
de proyectos existentes no cambia.

Rama: `feature/koke/cambios-infraestructura/2026-12-10`.

## Cambios realizados

- `TipoCondominio`:
  - Lista estática `creables` con Torres y Edificio.
  - Getter `puedeCrearse`.
  - Se mantienen `casas` y `mixto` y su parseo para compatibilidad.
- Wizard de creación (`proyecto_wizard_screen.dart`):
  - El paso de tipo de condominio itera solo `TipoCondominio.creables`.
- Texto descriptivo del módulo de superadmin actualizado para mencionar solo
  torres y edificios.
- Test nuevo `tipo_condominio_test.dart` para la lista de tipos creables y el
  parseo de los tipos existentes.

## Decisiones de diseño

- No se eliminan los valores del enum para no romper la visualización de datos
  existentes.
- La pantalla de edición sigue mostrando el tipo actual en modo lectura.

## Verificación

- `flutter analyze` sobre superadmin y tests: sin issues.
- `flutter test test/features/superadmin`: 37 pruebas aprobadas.
- `flutter build web --release`: build exitoso.

## Pendientes

- Validar en staging tras el merge a `dev` que el wizard solo muestra Torres y
  Edificio.
