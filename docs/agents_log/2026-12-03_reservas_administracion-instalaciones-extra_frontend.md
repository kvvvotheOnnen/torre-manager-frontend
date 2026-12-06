# Frontend - Administración de reservas de instalaciones extra

- **Fecha:** 2026-12-03
- **Branch:** `feature/koke/administracion-instalaciones-extra/2026-12-03`
- **Contexto:** El módulo de reserva del residente ya existía. Se conecta el módulo "Instalaciones extra" del dashboard administrador con la gestión existente y se reorganiza la bandeja de solicitudes en Solicitudes e Historial.

## Cambios realizados

- `admin_dashboard_screen.dart`: el módulo `instalaciones_extra` ahora navega a la ruta existente `/reservas`, donde administrador y conserje ven la gestión habilitada por `reservas.gestionar`.
- `reservas_screen.dart`:
  - Título "Administración de instalaciones extra" cuando el usuario solo tiene capacidades de gestión.
  - Selector principal con dos secciones: **Solicitudes** (pendientes) e **Historial**.
  - El historial agrupa aprobadas, rechazadas y canceladas.
  - Filtros `ChoiceChip`: Todas, Aprobadas y Rechazadas, con contadores.
  - Estados vacíos y subtítulos adaptados a cada sección y filtro.
- `reserva_crear_dialog.dart`: el botón siempre indica "Enviar solicitud" y se agrega un aviso de que la solicitud quedará pendiente hasta ser aprobada o rechazada.
- `rechazar_reserva_dialog.dart`: el motivo se limita a 100 caracteres con validación explícita.

## Decisiones de diseño

- No se agrega una ruta nueva ni se modifica el redirect de roles: se reutiliza `/reservas`, que ya distingue la vista de residente de la vista de gestión por capacidades. El backend sigue siendo la fuente de seguridad.
- La vista de gestión se mantiene para administrador y conserje, según lo definido para el módulo.
- Las canceladas se conservan dentro del historial, agrupadas en el filtro de rechazadas como ya ocurría.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 183 tests aprobados, incluidos los tests existentes de reservas y del dashboard admin.
- No se modificó la base de datos ni el flujo de reserva del residente más allá del texto del botón y el aviso de estado pendiente.

## Pendientes

- Validación manual en escritorio y móvil del flujo residente → administrador/conserje → historial.
- Evaluar paginación del historial cuando crezca el volumen de solicitudes.
