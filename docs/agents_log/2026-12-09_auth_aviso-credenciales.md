# 2026-12-09 - Auth - Aviso de credenciales incorrectas

## Contexto

Al ingresar credenciales inexistentes o incorrectas, el login se “refrescaba” sin mostrar un aviso. Se corrigió la navegación durante la carga y se agregó feedback visible.

Rama: `feature/koke/gastos-comunes-multas/2026-12-09`

## Causa

- El redirect de `AuthLoading` enviaba al splash cuando la ubicación era `/login`, desmontando la pantalla durante la carga.
- Al llegar `AuthError`, el router creaba una nueva `LoginScreen` ya en error, por lo que el listener del `BlocConsumer` no alcanzaba a ejecutarse.
- Además, un token antiguo podía adjuntarse al login y un 401 podía disparar `SesionExpirada`, reemplazando el error de credenciales.

## Cambios realizados

- `app_router.dart`: durante `AuthInitial` / `AuthLoading` se permite permanecer en `/login` y `/registro`.
- `dio_client.dart`: el login no adjunta `Authorization` y su 401 no dispara `onUnauthorized`.
- `auth_repository_impl.dart`: un 401 se traduce a “Correo o contraseña incorrectas.”; otros errores usan el mensaje del backend si viene.
- `login_screen.dart`: banner inline rojo para `AuthError`, manteniendo SnackBar y feedback háptico.
- Se cambió a `Wrap` la fila de “¿Aún no tienes cuenta?” para evitar overflow en anchos reducidos.
- Nuevo test `login_screen_test.dart` que valida la aparición del aviso con credenciales incorrectas.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 295 pruebas aprobadas.

## Pendientes

- Validar manualmente el flujo completo contra el backend real.
