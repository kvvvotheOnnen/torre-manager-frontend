# 2026-12-02 - Administrador sin capacidades de residente

- Fecha: 2026-12-02
- Branch: feature/koke/administrador-sin-capacidades-residente/2026-12-02
- Contexto: al entrar como administrador a las pantallas compartidas de reservas y control de acceso, el sidebar marcaba dos funciones a la vez. El backend dejó de entregar al administrador las capacidades exclusivas de residente; faltaba alinear los fallbacks locales que se usan cuando falla `/api/dashboard/funciones`.

## Cambios realizados

- `control_acceso_screen.dart`: el fallback por rol ya no asigna `misVisitas` al administrador; queda con bitácora, registro y configuración. El superadmin conserva el comodín.
- `reservas_screen.dart`: el fallback de solicitud solo habilita a residente, propietario y superadmin; el administrador queda en modo gestión.

## Decisiones

- No se modificó el router ni la selección por ruta del sidebar: al dejar de recibir las funciones de residente, cada pantalla compartida queda con una sola entrada.
- Los fallbacks reflejan la misma política del backend para no habilitar llamadas que terminarían en 403 si la carga de funciones falla.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 174 tests aprobados.

## Pendientes

- Separar staff (administrador/conserje) de residentes/propietarios en el siguiente hito.
- Push manual de la rama.
