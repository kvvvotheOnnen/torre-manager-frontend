# 2026-12-06 · Barra lateral administrativa unificada

- **Rama:** `feature/martin/mejoras-ui/2026-12-05`
- **Módulo:** Dashboard / navegación administrativa
- **Alcance:** frontend; sin cambios de backend, permisos ni base de datos.

## Contexto

El administrador veía la barra lateral de dos formas distintas: en el panel aparecían los módulos generales del proyecto, pero al entrar a Paquetería, Control de acceso, Registro de conserjes o Alertas la barra cambiaba al menú de funciones del recinto. Lo mismo ocurría en Servicios, Marketplace y Reservas. Además, Instalaciones extra estaba mezclado con la gestión de reservas.

Se acordó usar la misma navegación administrativa en todos los módulos y separar:

- **Instalaciones extra**, que por ahora abre la pantalla de “Próximamente” porque el backend no expone un CRUD de instalaciones.
- **Gestión de reservas**, como acceso independiente a la pantalla actual de administración de reservas.

## Cambios

### Navegación compartida

- Nuevo `lib/features/dashboard/presentation/widgets/admin_secciones.dart`:
  - `construirSeccionesAdmin(...)` genera Navegación/Panel, Módulos del proyecto, Módulos generales y el acceso “Gestión de reservas”.
  - “Gestión de reservas” se inserta justo después de Instalaciones extra; si el módulo no existe, se agrega al final.
  - `rutaAdminModulo`, `iconoAdminModulo` y `abrirModuloAdmin` centralizan rutas, iconos, cierre del drawer y aviso de módulo deshabilitado.
  - `seccionesAdmin(...)` usa el `ModulosDashboardBloc` global y tolera su ausencia en pruebas aisladas.
  - Instalaciones extra abre `AppRoutes.adminModulo('instalaciones_extra')`, que muestra “Próximamente”.

### Pantallas administrativas

- `shell_funciones.dart`: para administrador usa las secciones administrativas; residente y conserje conservan las funciones.
- `admin_dashboard_screen.dart`: usa el helper compartido; se eliminaron las secciones y rutas duplicadas locales.
- `servicios_screen.dart`, `marketplace_screen.dart` y `reservas_screen.dart`: el administrador usa la barra administrativa; los demás roles mantienen sus secciones actuales.
- `gastos_comunes_screen.dart`, `cambio_unidad_residente_screen.dart` y `gestion_residentes_screen.dart`: la barra administrativa se combina con la sección local de cada módulo (Gastos, Cambio de unidad o Gestión de residentes) para no perder sus submenús.
- `modulo_proximamente_screen.dart` y `asistente_admin_screen.dart`: para administrador se envuelven en `ShellFunciones`, de modo que Instalaciones extra e IA admin también mantengan la barra; el resto de roles conserva el `Scaffold` anterior.
- `main.dart`: al resolverse un proyecto, si el usuario es administrador se solicitan los módulos del dashboard para que la barra funcione también al entrar directo por URL.

## Decisiones

- No se creó una pantalla de instalaciones ni un catálogo de solo lectura: el usuario pidió **“por ahora próximamente”**. La ruta dinámica existente evita duplicar código.
- “Gestión de reservas” se mantiene como acceso separado de Instalaciones extra y abre la pantalla actual de reservas.
- Los submenús internos de Gastos comunes, Cambio de unidad y Gestión de residentes se conservan como sección adicional; eliminarlos habría roto la navegación de esas pantallas.
- No se modificaron permisos ni rutas del backend.

## Verificación

- `dart format` sobre los 14 archivos de código y tests: 0 cambios pendientes.
- `flutter analyze lib test`: **No issues found!** (8.3 s).
- `flutter test`: **221 pruebas aprobadas**.
- `git diff --check`: sin errores.
- Test nuevo `test/features/dashboard/admin_secciones_test.dart` con 4 pruebas de orden, selección, extras y rutas.
- Se actualizó `test/features/dashboard/admin_dashboard_screen_test.dart` para validar “Navegación” y “Gestión de reservas”.

## Pendientes

- Validación visual en la app real con una cuenta administradora: escritorio y móvil, cambio de módulo y apertura del drawer.
- Confirmar que la carga de módulos al entrar directo por URL muestra la barra completa.
- Revisar el comportamiento de los submenús extra en Gastos comunes, Cambio de unidad y Gestión de residentes.
- Instalaciones extra queda en “Próximamente”; un CRUD real requiere backend y una tarea aparte.
- Sin commit ni push.
