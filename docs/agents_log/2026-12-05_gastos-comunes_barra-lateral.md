# 2026-12-05 - Gastos comunes: barra lateral en la vista de residente

- Fecha: 2026-12-05
- Branch: feature/Namish017/s3-imagenes/2026-12-03
- Contexto: la vista de "Gastos comunes" para propietario/residente mostraba un `Scaffold` con `AppBar` propio y sin la barra lateral que sí aparece en Reservas y otros módulos del residente.

## Cambios realizados

- `lib/features/gastos_comunes/presentation/screens/mis_gastos_comunes_screen.dart`:
  - Se reemplazó el `Scaffold`/`AppBar` por el widget compartido `ShellFunciones`.
  - La pantalla ahora solicita las funciones del dashboard y las usa para construir la barra lateral, igual que Reservas, Paquetería y Control de acceso.
  - Se eliminaron el botón de volver propio y el logout del `AppBar`; ambos quedan cubiertos por la barra superior y la barra lateral de `ShellFunciones`.
  - Se conservó sin cambios el `BlocConsumer`, el estado de cuenta, el refresco, el detalle de boletas y el inicio de pago.
- `test/features/gastos_comunes/mis_gastos_comunes_screen_test.dart`:
  - Se agregó un fake de `FuncionesDashboardRepository` y un `FuncionesDashboardBloc` para el shell.
  - La prueba ahora navega con `GoRouter` a la ruta de gastos del residente.
  - Se verifica que se renderiza `AppShell` y que aparece la sección "COMUNIDAD" de la barra lateral, además de las boletas.

## Decisiones

- Se reutilizó `ShellFunciones` en lugar de duplicar la construcción de secciones en la pantalla.
- El cambio es solo de presentación/navegación; no se modificaron rutas, permisos, backend ni lógica de pagos.
- En escritorio la barra lateral queda fija; en móvil se usa el drawer estándar de `AppShell`.

## Verificación

- `dart format` sobre la pantalla y su test: 2 archivos formateados.
- `flutter analyze lib/features/gastos_comunes test/features/gastos_comunes`: "No issues found!".
- `flutter test test/features/gastos_comunes`: 22 pruebas aprobadas.
- No se hizo commit ni push.

## Pendientes

- Validar visualmente en la app con sesión de propietario/residente: barra lateral en escritorio, drawer en móvil y selección de "Gastos comunes".
- Confirmar que el botón de volver al panel y el logout del shell funcionan desde esta pantalla.
