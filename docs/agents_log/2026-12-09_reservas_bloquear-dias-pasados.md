# 2026-12-09 — Reservas: bloquear días pasados (frontend)

- **Fecha:** 2026-12-09
- **Rama:** `feature/koke/reservas-bloquear-dias-pasados/2026-12-09`
- **Módulo:** Reservas de espacios comunes

## Contexto

El calendario mostraba los días anteriores a hoy como disponibles y permitía
tocarlos para iniciar una reserva. Ahora el backend envía el estado `pasado` y
el frontend lo bloquea visual y funcionalmente.

## Cambios

### `EstadoDia`
- Nuevo estado `pasado`.
- Parseo desde `'pasado'` y etiqueta interna `No disponible`.

### `estado_reserva_visual.dart`
- Color muted para días pasados.
- Ícono de día bloqueado.

### `calendario_reserva_view.dart`
- Las celdas pasadas no ejecutan la acción de reserva.
- La celda pasada sólo se distingue por su color; no muestra texto ni ícono.
- La leyenda excluye el estado pasado para no mostrarlo como una categoría más.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test test/features/reservas`: 25 pruebas aprobadas.
- `flutter test`: 281 pruebas aprobadas.
- Se agregó prueba de que un día pasado no dispara la selección y un día
  disponible sí.

## Pendientes

- Probar visualmente el calendario en local.
- Merge a `dev` después de la revisión.
- No se hizo push.
