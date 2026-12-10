# 2026-12-10 - Estado "sin unidad vinculada" para residentes huérfanos (Frontend)

## Contexto

Task 26. Rama: `feature/koke/estado-huerfano/2026-12-10`.
Tras la task 25 (backend), un arrendatario liberado pierde acceso al proyecto y
queda sin proyectos activos. El router lo lleva a `SolicitudPendienteScreen`,
que decidía el mensaje por la última solicitud y mostraba textos engañosos.

## Cambios realizados

- `solicitud_pendiente_screen.dart`: nuevo `_sinUnidadVinculada()` usado cuando
  la última solicitud está `aprobada` o no existe. Título "No tienes una unidad
  vinculada", mensaje para pedir a la administración que lo anexe, botón
  "Actualizar" (recarga solicitud y proyectos) y "Volver al inicio de sesión".
- Los estados `pendiente` y `rechazada` no cambian.

## Decisiones de diseño

- Sin cambios en backend: a esta pantalla solo se llega sin proyectos activos,
  así que "aprobada" en este punto equivale a no tener unidad. Si la aprobación
  ocurre con la pantalla abierta, "Actualizar" lleva al dashboard como antes.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 313 OK. Nuevos casos en `solicitud_pendiente_screen_test.dart`
  (solicitud aprobada y sin solicitud muestran el estado huérfano).

## Pendientes

- Prueba manual con un arrendatario liberado (requiere el backend de la task 25).
- Push de la rama (manual).
