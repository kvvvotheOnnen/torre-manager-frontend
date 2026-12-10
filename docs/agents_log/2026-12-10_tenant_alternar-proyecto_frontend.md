# 2026-12-10 - Alternar entre proyectos desde el dashboard (Frontend)

## Contexto

Task 24. Rama: `feature/koke/alternar-proyecto-dashboard/2026-12-10`.
El residente/propietario no tenía forma de cambiar de proyecto tras el login;
admin y conserje ya contaban con `AppProjectSelector`.

## Cambios realizados

- Entidad `UnidadDelProyecto` (`superadmin/domain/entities`) con `etiqueta`
  ("1203 · Torre A"), y `ProyectoDetalle.unidades` (opcional).
- `UnidadDelProyectoDTO` en `proyecto_detalle_dto.dart`; parsing solo en el DTO.
- `ProjectOption.detalle` opcional, mostrado atenuado junto al nombre en
  `AppProjectSelector`.
- `ResidentDashboardScreen`: selector en `AppTopBar` cuando hay 2+ proyectos,
  con las unidades del usuario en cada uno. El listener existente ya refresca
  funciones y resumen al cambiar.
- Admin, conserje y residente muestran `roleLabel` según `rolActivo` del
  proyecto (el rol puede variar entre proyectos).

## Decisiones de diseño

- La entidad vive junto a `ProyectoDetalle` (superadmin) porque es lo que
  entrega `ListarMisProyectosUseCase`; evita una dependencia superadmin→tenant.
- No se navega al cambiar: el selector solo existe en el dashboard.
- `NotificacionesBloc` no se refresca: las notificaciones son por usuario.
- Fuera de alcance: elegir una unidad dentro del mismo proyecto.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 317 OK. Nuevos: DTO (`unidades` presente/ausente),
  `tenant_bloc_test.dart` (cambio de proyecto conserva lista, actualiza rol y
  persiste; ignora proyecto desconocido), `app_project_selector_test.dart`.
- No se agregó widget test del dashboard residente completo (requiere montar
  varios blocs y router); se cubre con el test del selector y del bloc.

## Pendientes

- Prueba manual con un propietario con unidades en dos proyectos.
- Push de la rama (manual).
