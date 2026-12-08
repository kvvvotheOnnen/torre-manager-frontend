# Dashboard de métricas - Segmento 1: navegación lateral

- **Fecha:** 2026-12-08
- **Branch:** `feature/koke/dashboard-metricas/2026-12-08`
- **Repositorio:** `torre_manager_frontend`

## Contexto

Antes de reemplazar las tarjetas centrales de los dashboards por métricas, se
verificó que todos los módulos siguieran siendo accesibles desde el panel
izquierdo. La revisión detectó tres casos donde la navegación se perdía y un
acceso duplicado a reservas.

## Cambios realizados

- Nuevo helper `seccionesNavegacionPorRol` que unifica la barra lateral:
  - administrador: módulos del proyecto y generales;
  - conserje y residente: Panel + funciones autorizadas.
- `ShellFunciones` ahora delega la navegación al helper común.
- `Gestión de residentes` solicita las funciones y conserva el sidebar para el conserje.
- `Registro de otros empleados` conserva todos los módulos del administrador.
- `Asistente IA` del residente usa el shell compartido con barra lateral.
- Servicios, Marketplace, Reservas y otros módulos usan el mismo helper, sin listas propias por rol.
- `Instalaciones extra` abre la pantalla real de reservas (`/reservas`).
- Se eliminó el acceso duplicado "Gestión de reservas".
- Pruebas de secciones administrativas y de navegación por funciones.

## Decisiones de diseño

- Un único helper decide la navegación por rol activo.
- El rol activo se toma de `TenantBloc`; si no está disponible, se usa el rol del usuario.
- Los administradores mantienen el catálogo de módulos del backend; el resto de roles usan las funciones autorizadas.
- El helper admite funciones inyectadas para facilitar pruebas sin depender de blocs.

## Verificación

- `flutter analyze`: sin problemas.
- `flutter test`: 256 pruebas en verde.
- Se actualizaron las pruebas de `admin_secciones` y se agregó cobertura para navegación por funciones.

## Pendientes

- Segmento 2: endpoint backend de métricas operativas para administrador y conserje.
