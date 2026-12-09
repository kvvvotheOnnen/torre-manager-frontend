# Módulo de registro de otros empleados (Frontend)

- Fecha: 2026-12-04
- Branch: `feature/kvvvotheOnnen/registro-empleados/2026-12-04`

## Contexto

Se dio funcionalidad al módulo “Registro de otros empleados”. La tarjeta ya
aparecía en el dashboard del administrador, pero abría la pantalla de
“Próximamente”. La referencia visual usada fue el módulo de Gastos Comunes.

## Cambios realizados

- Feature `lib/features/empleados` con capas domain/data/presentation.
- Pantalla `RegistroEmpleadosScreen`:
  - `AppShell`, `AppTopBar`, notificaciones y drawer móvil.
  - Secciones laterales “Trabajadores” e “Historial”.
  - Header con `SectionHeader` y botón “Agregar trabajador”.
  - Tarjetas con `GlassCard` para cada trabajador.
  - Sueldo bruto en CLP:
    - Input de sólo enteros.
    - Confirmación con monto formateado antes de guardar.
    - Visualización bloqueada con icono de candado y botón “Editar sueldo”.
  - Eliminación con confirmación.
  - Historial con altas, cambios de sueldo y eliminaciones, incluyendo usuario y
    fecha.
  - Estados de carga, error y vacío con `AppEmptyState`.
- Formulario de alta de trabajador con nombre, ocupación, RUT validado, teléfono
  y teléfono de emergencia.
- Se dejó un único botón centrado para agregar trabajadores.
- `EmpleadosBloc` con carga, alta, actualización de sueldo, eliminación, cambio
  de vista y mensajes.
- Endpoints agregados en `AppConfig`.
- Ruta `AppRoutes.registroEmpleados` y guard de acceso para administrador.
- Mapeo del módulo en dashboard, `funcion_rutas` e icono de función.
- Registro del bloc en `main.dart`.
- Tests:
  - DTOs de empleado e historial.
  - Bloc de empleados.
  - Widget de tarjeta de empleado para confirmación/formato y bloqueo del sueldo.

## Decisiones de diseño

- Sólo se edita el sueldo; los datos personales no se editan en esta tarea.
- El sueldo se interpreta como monto bruto mensual en CLP.
- La navegación móvil queda en el drawer, igual que Gastos Comunes.
- No se modificó el módulo existente de Servicios Recomendados.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 209 pruebas aprobadas.

## Ajuste posterior

- Se retiró toda la UI de sueldo de la tarjeta del trabajador: campo editable,
  visualización bloqueada, botón “Editar sueldo” y confirmación de actualización.
- La tarjeta ahora muestra solo datos del trabajador y la acción de eliminar.
- No se modificó el backend: el alta ya creaba al trabajador con
  `sueldo_bruto = null` y el endpoint de actualización queda disponible para
  una futura funcionalidad de nómina.
- El historial existente se conserva intacto.

## Pendientes

- Validación manual en escritorio y móvil.
- Push manual de la rama.
