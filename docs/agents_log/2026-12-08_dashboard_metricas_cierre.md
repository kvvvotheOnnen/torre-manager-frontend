# Dashboard de métricas - Cierre frontend

- **Fecha:** 2026-12-08
- **Branch:** `feature/koke/dashboard-metricas/2026-12-08`
- **Repositorio:** `torre_manager_frontend`

## Contexto

Cierre de la implementación frontend de los dashboards de administrador,
conserje y residente.

## Entregado

- Navegación lateral unificada por rol en todas las pantallas de módulos.
- Capa de datos, DTOs, repositorio, casos de uso y blocs de métricas.
- Dashboard de administrador con resumen de gastos, votaciones, unidades y pendientes.
- Dashboard de conserje con solo las métricas autorizadas.
- Dashboard de residente con deuda, próximo gasto, noticias y votaciones con semáforo.
- Sidebar consistente en Gestión de residentes, Registro de empleados y Asistente IA.
- Instalaciones extra abre la pantalla real de reservas y se eliminó el acceso duplicado.

## Verificación final

- `flutter analyze`: sin problemas.
- `flutter test`: **265 pruebas en verde**.

## Commits del segmento

- `b79f71b` refactor(navegacion): unificar sidebar por rol y asegurar modulos accesibles
- `57d55b3` feat(dashboard): agregar datos y blocs de metricas en frontend
- `79fddad` feat(dashboard): mostrar metricas en paneles de admin y conserje
- `25af253` feat(dashboard): mostrar resumen de metricas para residente

## Pendientes

- Ninguno para esta feature. Los push quedan a cargo del usuario.
