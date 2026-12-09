# 2026-12-09 — Reservas: bloqueo de días por administrador (frontend)

- **Fecha:** 2026-12-09
- **Rama:** `feature/koke/reservas-bloqueo-dias/2026-12-09`
- **Módulo:** Reservas de espacios comunes

## Contexto

Se agregó la pestaña “Bloqueos” dentro de la gestión de reservas. El
administrador puede navegar el calendario, bloquear un día con un motivo y
desbloquearlo después. El residente ve el día bloqueado como no disponible y
no recibe el motivo.

## Cambios

### Modelo y datos

- `EstadoDia.bloqueado`.
- Entidad y DTO `BloqueoReserva`.
- `DiaCalendario` incluye el bloqueo opcional.
- Datasource, repositorio y casos de uso para listar, bloquear y desbloquear.

### BLoC

- Historial de bloqueos en el estado.
- Eventos para cargar historial, bloquear y desbloquear.
- Refresco del calendario y del historial tras cada operación.

### Interfaz

- Nueva pestaña “Bloqueos”, visible solo con la acción `bloquear_dias`.
- Calendario en modo bloqueo:
  - día disponible → abre diálogo para bloquear;
  - día bloqueado → abre confirmación para desbloquear;
  - día pasado o con reserva → sin acción de bloqueo.
- Diálogo de bloqueo con motivo obligatorio (máximo 200 caracteres).
- Historial con instalación, fecha, motivo, administrador, estado y fecha de
  desbloqueo.
- El calendario del residente muestra los días bloqueados con el mismo
  tratamiento visual que un día no disponible, sin motivo ni texto adicional.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test test/features/reservas`: 29 pruebas aprobadas.
- `flutter test`: 285 pruebas aprobadas.

## Pendientes

- Probar visualmente el flujo de bloquear/desbloquear en local.
- Merge a `dev` después de la revisión.
- No se hizo push.
