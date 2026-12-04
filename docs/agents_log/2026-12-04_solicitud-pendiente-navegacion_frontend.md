# Navegación de solicitud pendiente de residente

- Fecha: 2026-12-04
- Branch: `feature/kvvvotheOnnen/solicitud-pendiente-navegacion/2026-12-04`

## Contexto

Un residente con solicitud pendiente era redirigido a `/solicitud-pendiente`.
La vista no ofrecía una acción visible para volver al login en el estado
pendiente, y el botón de retroceso del navegador producía errores de navegación
porque el redirect volvía a enviar al usuario a la misma pantalla.

## Cambios realizados

- `solicitud_pendiente_screen.dart`:
  - Se agregó la acción visible “Volver al inicio de sesión” en todos los
    estados: cargando, pendiente, aprobada, rechazada, sin solicitud y error.
  - Se agregó `PopScope` para interceptar el back del navegador y del sistema.
  - El back abre un diálogo de confirmación; al confirmar se cierra sesión y el
    router redirige al login.
  - La barra superior ahora muestra una flecha de volver al login con
    confirmación, en lugar de depender del historial del navegador.
- `app_router.dart`:
  - Se reordenó la resolución de `splash`, `login` y `registro` según el estado
    del tenant, evitando rebotes entre dashboard y solicitud pendiente.
  - Se agregó un `errorBuilder` con una pantalla amigable y acciones para volver
    al login o ir al panel.
- `mi_solicitud_residente_bloc.dart`:
  - Se agregó el evento `MiSolicitudLimpiada`.
- `main.dart`:
  - Se limpia el estado de la solicitud propia cuando el usuario cierra sesión.
- Tests:
  - Nuevo widget test de `SolicitudPendienteScreen`: botón de volver al login,
    confirmación y back del sistema.
  - Nuevo test del bloc para verificar la limpieza de la solicitud.

## Decisiones de diseño

- Volver al login requiere cerrar sesión. No se permite navegar a `/login`
  manteniendo al usuario autenticado.
- El back no saca al usuario de la pantalla directamente: pide confirmación.
- No se modificó backend ni la lógica de aprobación/rechazo.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 198 pruebas aprobadas.
- Prueba manual pendiente en navegador y dispositivo móvil.

## Pendientes

- Validar el flujo real con un residente pendiente en web y móvil.
- Push manual de la rama (no realizado por el agente).
