# 2026-12-07 · Sistema de votaciones (frontend)

- **Rama:** `feature/koke/sistema-votaciones/2026-12-07`
- **Módulo:** Votaciones
- **Alcance:** frontend (feature, navegación, UI, tests)

## Contexto

El residente propietario puede votar en las votaciones activas y consultar el
historial; el arrendatario puede ver pero no votar. El administrador crea y
publica votaciones y ve resultados.

## Cambios realizados

- Feature `lib/features/votaciones` con capas domain/data/presentation:
  - entidades `Votacion`, `OpcionVotacion`, `ResultadoVotacion`, `EstadoVotacion`;
  - repositorio, DTO, datasource, repository impl, caso de uso de listar/crear/votar;
  - `VotacionesBloc`.
- Rutas `/votaciones` y `/votaciones/historial` (`AppRoutes` + GoRouter).
- `ShellFunciones` acepta `extras`; la barra izquierda muestra
  **Activas / Historial de votaciones**.
- `admin_secciones`: mapeo de `votaciones` a `/votaciones` + ícono.
- `icono_funcion`: `how_to_vote`.
- `modulo_general` (superadmin): agrega `votaciones` para deshabilitar por proyecto.
- `main.dart`: crea y provee `VotacionesBloc`; limpia al cerrar sesión.
- UI: `VotacionesScreen`, `VotacionCard`, `CrearVotacionDialog`.
  - Admin: listado, resultados y botón "Crear votación".
  - Residente: botones de voto si `puede_votar`; aviso para arrendatarios;
    muestra "Tu voto" si ya votó.
  - Historial: barras de resultados con votos y porcentaje.

## Decisiones

- La decisión de votar la resuelve el backend (`puede_votar`); el cliente no
  evalúa roles de propiedad.
- El administrador no ve botones de voto (su vista es de gestión).
- Sin cambios de autenticación ni almacenamiento.

## Verificación

- `flutter analyze`: **No issues found!**
- `flutter test`: **255 pruebas aprobadas** (incluye DTO, BLoC, tarjeta y diálogo).

## Pendientes

- Prueba manual en la app: crear votación, votar como propietario, ver aviso como
  arrendatario y consultar historial.
- Integración a `dev` y despliegue.
