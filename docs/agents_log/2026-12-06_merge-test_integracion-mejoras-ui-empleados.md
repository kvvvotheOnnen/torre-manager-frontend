# 2026-12-06 · Integración en rama de test: mejoras UI + registro de empleados

- **Rama:** `merge-test-mejoras-ui-dev-`
- **Módulos:** Dashboard/navegación, Marketplace (operaciones), Paquetería, Reservas,
  Servicios, Mi información, Empleados
- **Alcance:** frontend; integración para validación previa a `dev`

## Contexto

Se creó la rama de integración `merge-test-mejoras-ui-dev-` a partir de `dev` para
validar antes de integrar a `dev` (que despliega staging vía workflow). Sobre ella se
aplicaron:

1. `feature/martin/mejoras-ui/2026-12-05` (barra lateral unificada y mejoras de UI).
2. `feature/kvvvotheOnnen/registro-empleados/2026-12-04` (pantalla de empleados).

## Cambios realizados

- Merge `--no-ff` de ambas features sobre `dev`.
- Conflicto resuelto en `admin_dashboard_screen.dart`: la rama de UI había movido la
  navegación a `admin_secciones.dart` y eliminado `_rutaPara`/`_iconoPara` duplicados;
  se conservó esa estructura y se descartó el bloque antiguo de la rama de empleados.
- Se agregó el mapeo `'registro_empleados' => AppRoutes.registroEmpleados` en
  `rutaAdminModulo` (`admin_secciones.dart`) para que el módulo abra la pantalla real y
  no la de "Próximamente".
- Auto-merge correcto en `app_config.dart` (paths de empleados y de operaciones de
  marketplace) y `main.dart` (`EmpleadosBloc` + carga de módulos del dashboard al
  resolver el proyecto).
- Ruta `/admin/modulos/registro_empleados` verificada antes de la ruta genérica
  `/admin/modulos/:id`; el guard de admin la excluye de "Próximamente".

## Decisiones

- "Instalaciones extra" se mantiene según el diseño de la rama de UI: abre
  "Próximamente", y la pantalla real se accede por "Gestión de reservas".
- No se tocaron permisos ni rutas del backend.

## Verificación

- `flutter analyze`: **No issues found!**
- `flutter test`: **240 pruebas aprobadas.**

## Pendientes

- Prueba funcional (smoke/E2E): login administrador, "Registro de otros empleados"
  (listar, crear, sueldo, historial) y "Gestión de reservas".
- Si la validación pasa: `git switch dev && git merge --ff-only merge-test-mejoras-ui-dev-`
  y push manual a `origin/dev`.
