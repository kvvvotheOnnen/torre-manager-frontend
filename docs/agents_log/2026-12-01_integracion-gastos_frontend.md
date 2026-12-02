# Integración de gastos comunes — Frontend

- **Fecha:** 2026-12-01
- **Branch:** `feature/martin/prueba-integracion-gastos/2026-12-01`
- **Origen integrado:** `origin/feature/koke/gastos-comunes-recaudado-vs-gastos/2026-12-01`

## Contexto

Se creó una rama de prueba para unir la interfaz de control de acceso, reservas
y comunicados con la interfaz de gastos comunes.

## Cambios

- Merge `--no-ff` de la rama de gastos comunes.
- Conflicto único en `lib/core/router/app_router.dart`.
- Se conservaron las rutas de control de acceso y gastos comunes, y ambas se
  excluyeron del placeholder de módulos.
- El resto de archivos compartidos se integró automáticamente, incluidos
  `app_config.dart`, `funcion_rutas.dart`, `notificaciones_screen.dart` y
  `main.dart`.

## Verificación

- `flutter pub get`: dependencias resueltas.
- `flutter analyze`: sin issues.
- `flutter test`: 174 tests, 0 fallos.

## Pendientes

- Validación visual manual de ambos módulos en escritorio y móvil.
- Revisar la navegación del dashboard con gastos comunes habilitado.
