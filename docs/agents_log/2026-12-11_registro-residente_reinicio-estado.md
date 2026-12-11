# 2026-12-11 - Registro de residente: reinicio del asistente al reabrirlo

- **Branch:** `feature/koke/registro-residente-estado/2026-12-11` (desde `dev`).

## Contexto
Después de registrar un residente desde el login, volver a «Registrarse» mostraba el asistente en el paso final («registro exitoso»). No se podía registrar a otra persona sin pulsar «registrar otro».

## Causa
- `RegistroResidenteBloc` es global: se crea en `main.dart` y se entrega con `BlocProvider.value`. Su estado sobrevive a la navegación y al cierre de sesión.
- Tras un envío exitoso queda en `enviado: true`.
- El `initState` del asistente solo solicitaba proyectos y no reiniciaba el estado. Por eso el builder (`state.enviado ? 5 : _paso`) y el listener llevaban al paso final.
- La aprobación de la solicitud y el login o logout no tienen relación con el problema.

## Cambios
- `registro_wizard_screen.dart`: al abrir, `initState` despacha `RegistroReiniciado` antes de `RegistroProyectosSolicitados`.
- Nuevo test de widget, `test/features/registro_residente/presentation/screens/registro_wizard_screen_test.dart`. Deja el bloc en `enviado: true`, monta la pantalla y verifica que el asistente parta en «Elige tu condominio».

## Decisiones
- El reinicio se hace al abrir la pantalla, sin tocar el listener de `AuthBloc`. El registro es público y no depende de la sesión, así que limpiar al abrir cubre todos los caminos de entrada.

## Verificación
- El test nuevo falla sin la corrección (`enviado` sigue en `true`) y pasa con ella.
- `flutter analyze` no encuentra problemas.
- `flutter test`: 369 tests pasan.

## Pendientes
- Prueba manual: registrar, volver al login y entrar de nuevo a «Registrarse».
