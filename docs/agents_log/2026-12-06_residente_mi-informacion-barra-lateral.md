# Ajuste de barra lateral en Mi Información

- **Fecha:** 2026-12-06
- **Rama:** `feature/martin/mejoras-ui/2026-12-05`
- **Módulo:** Residente / Mi Información

## Contexto

La pantalla **Mi Información** usaba un `Scaffold` con `AppBar` propio, por lo
que al entrar se perdía la barra lateral y el resto de la navegación que sí
aparecen en los demás módulos del residente.

## Cambios

- `MiInformacionScreen` ahora usa `ShellFunciones`, igual que Gastos comunes y
  el resto de módulos.
- Se solicitan las funciones del residente al iniciar la pantalla.
- Se eliminaron el `Scaffold`, el `AppBar`, el botón Volver y el logout propios;
  el shell entrega la barra lateral, el drawer en móvil y el cierre de sesión.
- Se mantuvo intacto el contenido: credencial, unidades vinculadas, recarga y
  estados de carga/error.
- Se agregó un `ScrollController` propio al `AppScrollView` para evitar que el
  cuerpo y la barra lateral compartan el `PrimaryScrollController` en pantallas
  anchas.
- Se agregó `mi_informacion_screen_test.dart`, que verifica que la pantalla se
  renderiza dentro de `AppShell`, conserva la sección Comunidad y muestra la
  credencial y la unidad.

## Verificación

- `dart format`: sin cambios pendientes.
- `flutter analyze lib/features/residente test/features/residente`: sin issues.
- `flutter test test/features/residente`: 5 pruebas aprobadas.
- Sin cambios de backend.
- Sin commit ni push.

## Pendientes

- Validación visual en escritorio, tablet y móvil.
- Confirmar que la función **Mi Información** aparece seleccionada en la barra
  lateral.
