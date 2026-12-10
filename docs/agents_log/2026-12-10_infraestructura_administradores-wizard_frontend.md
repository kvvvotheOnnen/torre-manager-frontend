# 2026-12-10 - Administradores en wizard de creación de proyecto (Frontend)

## Contexto

El paso de administradores del wizard ahora permite:
- Crear cuentas nuevas (pendientes hasta finalizar).
- Anexar administradores existentes de otros proyectos.
- Mantener entre 1 y 8 administradores en total.

Rama: `feature/koke/cambios-infraestructura/2026-12-10`.

## Cambios realizados

- Nuevo `NuevoAdministrador` (nombre, correo, password) para cuentas pendientes.
- Nuevo diálogo reutilizable `DialogoNuevoAdministrador`:
  - En el módulo de superadmin mantiene la creación inmediata.
  - En el wizard (`modoPendiente`) devuelve la definición sin llamar al backend.
  - El selector de proyectos se oculta en el wizard.
- Nuevo `DialogoAnexarAdministradores` para seleccionar existentes de otros
  proyectos, con límite de cupos.
- `_pasoAdministradores` rediseñado:
  - Sección “Crear administrador”.
  - Lista de administradores existentes seleccionados y cuentas pendientes.
  - Contador `X/8`, acciones para quitar y botón de anexar existentes.
  - `admin@torremanager.test` aparece desde la lista real de administradores
    (se ordena primero cuando está presente).
- El paso 5 ya no guarda administradores en el borrador: solo valida y avanza.
- La finalización envía `admin_ids` + `administradoresNuevos`; el backend los
  crea y anexa de forma atómica.
- Validaciones locales: 1..8, correos repetidos, correo ya existente y
  contraseña mínima.

## Decisiones de diseño

- Las cuentas se crean solo al finalizar, evitando residuos si se cancela.
- Los administradores existentes también se anexan hasta la finalización.
- La lista de anexables usa el endpoint existente de administradores; no se
  agrega API nueva.

## Verificación

- `flutter analyze` sobre superadmin y tests: sin issues.
- `flutter test test/features/superadmin`: 39 pruebas aprobadas.
- `flutter build web --release`: build exitoso.

## Pendientes

- Validación manual en staging: crear pendientes, anexar existentes, llegar a 8,
  cancelar antes de finalizar y confirmar que no se crean cuentas.
