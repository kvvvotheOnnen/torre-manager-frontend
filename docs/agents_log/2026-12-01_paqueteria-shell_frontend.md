# Frontend - Shell de paquetería

- **Fecha:** 2026-12-01
- **Branch:** `feature/martin/control-acceso-notificaciones/2026-11-24`
- **Contexto:** La vista de paquetería no conservaba la barra lateral del panel y el administrador abría una pantalla de “próximamente” en lugar de la gestión que usa el conserje.

## Cambios realizados

- Nuevo helper reutilizable `lib/features/dashboard/presentation/widgets/shell_funciones.dart` con `ShellFunciones`, que construye `AppShell`, secciones de navegación, `AppTopBar`, botón de volver al panel y cierre de sesión.
- `MisPaquetesScreen` y `PaqueteriaGestionScreen` ahora usan `ShellFunciones` y mantienen su contenido dentro de `AppContent`.
- La gestión conserva el botón flotante “Registrar paquete” mediante el slot `floatingActionButton` del helper.
- La función de paquetería queda seleccionada tanto en `/paqueteria` como en `/paqueteria/gestion`.
- `_rutaPara` del dashboard administrador mapea `paqueteria` a `AppRoutes.paqueteriaGestion`, de modo que el administrador abre la misma gestión que el conserje.

## Decisiones de diseño

- Se extrajo el shell compartido en lugar de duplicar la construcción de `AppShell` en cada módulo.
- No se modificaron endpoints, permisos ni lógica de negocio: administrador y conserje ya contaban con `paqueteria.gestionar`.
- El helper solicita las funciones del dashboard para que el sidebar también funcione al entrar directamente a la pantalla.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 140 tests aprobados.

## Pendientes

- Validación visual manual en escritorio y móvil con usuarios administrador, conserje, propietario y residente.
- Revisar que el botón flotante no tape contenido en pantallas pequeñas con el teclado abierto.

## Ajuste posterior

- Se eliminó la sección "Navegación" con el ítem "Panel" del sidebar de `ShellFunciones`, por solicitud del usuario.
- Se conserva la sección "Comunidad / Funciones del recinto", el topbar, el botón de volver al panel y el resto de la navegación.
- Verificación: `flutter analyze` sin issues y `flutter test` con 140 tests aprobados.

## Ajuste de uniformidad

- Se restauró la sección "Navegación" con el ítem "Panel" en el sidebar de Paquetería, para mantener la misma estructura que Reservas, Marketplace y Servicios.
- Verificación: `flutter analyze` sin issues y `flutter test` con 140 tests aprobados.
