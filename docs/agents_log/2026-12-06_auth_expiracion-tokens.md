# 2026-12-06 · Autenticación: expiración de tokens y logout

- **Rama:** `merge-test-mejoras-ui-dev-`
- **Módulo:** Auth
- **Alcance:** frontend (interceptor, logout, UX de sesión expirada)

## Contexto

El backend ahora expira los tokens de sesión. El cliente necesitaba revocar el
token en el servidor al cerrar sesión y manejar el 401 para volver al login con
un mensaje cuando la sesión expira a mitad de uso.

## Cambios realizados

- `AppConfig.logoutPath = '/api/logout'`.
- `AuthRemoteDataSource.logout()`: `POST /api/logout`.
- `AuthRepositoryImpl.cerrarSesion()`: intenta logout en el servidor (best effort)
  y luego limpia el token local.
- `DioClient`: nuevo `onUnauthorized`; en `onError` 401 con header `Authorization`
  (y salvo la ruta de logout) limpia el token y notifica una sola vez.
- `main.dart`: conecta `onUnauthorized` con el `AuthBloc` mediante `SesionExpirada`
  (usando setter para evitar el ciclo de dependencias en el arranque).
- `AuthEvent`: nuevo `SesionExpirada`.
- `AuthState`: `AuthUnauthenticated` acepta `mensaje` opcional.
- `AuthBloc`: `SesionExpirada` cierra la sesión y emite
  `AuthUnauthenticated(mensaje: 'Tu sesión expiró. Inicia sesión nuevamente.')`.
- `LoginScreen`: muestra un aviso con ese mensaje.
- Tests: `dio_client_test.dart` (401 limpia/notifica, logout no dispara) y
  `auth_bloc_test.dart` (`SesionExpirada` cierra y emite mensaje).

## Decisiones

- El 401 de login y de logout no disparan la notificación de sesión expirada.
- El mensaje se muestra como aviso en la tarjeta de login (no depende de timing
  de listeners al navegar).
- Sin refresh token: al expirar, el usuario vuelve a iniciar sesión.

## Verificación

- `flutter analyze`: **No issues found!**
- `flutter test`: **244 pruebas aprobadas.**

## Pendientes

- Prueba manual: iniciar sesión, dejar expirar (o revocar token) y confirmar el
  aviso + retorno al login.
- Commit/push y despliegue según autorización.
