# Control de acceso — Frontend

- **Fecha:** 2026-12-01
- **Branch:** `feature/martin/control-acceso-notificaciones/2026-11-24`
- **Módulo:** `control_acceso`

## Contexto

Se implementó la pantalla del módulo de control de acceso, con vistas
condicionadas por las capacidades que entrega el backend.

## Cambios

### Feature nueva

- `lib/features/control_acceso` con:
  - Entidades de dominio: visitas, accesos, vehículos, estacionamientos,
    configuración y unidades con ocupantes.
  - Repositorio, DTOs, datasource y repositorio con traducción de errores.
  - Casos de uso para visitas, accesos, bitácora, estacionamientos y
    configuración.
  - `ControlAccesoBloc` con carga, creación, cancelación, registro de entrada y
    salida, filtros y configuración.

### Interfaz

- Pantalla `/admin/modulos/control_acceso` con vistas:
  - **Mis visitas**: residentes y propietarios crean y cancelan visitas.
  - **Accesos**: visitas esperadas, bitácora y registro de entrada/salida.
  - **Estacionamientos**: estado de espacios de visita.
  - **Configuración**: hora límite y tolerancia, solo administrador.
- Diálogos para crear visita, registrar entrada, registrar salida y confirmar
  cancelación.
- La vista inicial depende de la función del dashboard que abrió el módulo
  (`Mis visitas` o `Control de acceso`).
- El selector de unidad de “Registrar entrada” usa un buscador con overlay,
  reutilizado desde el registro de paquetes. Permite buscar por edificio,
  unidad o nombre de residente.

### Buscador reutilizable

- Nuevo `lib/core/widgets/buscador_unidad.dart`.
- Reemplaza el selector privado de paquetería y el dropdown de unidad de
  control de acceso.
- Incluye filtrado por varios términos, selección, limpieza y validación.
- En control de acceso ya no se preselecciona la primera unidad: el conserje
  debe buscar y elegir.

### Integración

- Rutas en `AppConfig`.
- Ruta estática en `AppRoutes` y `app_router.dart`, antes de la ruta dinámica
  de módulos.
- Ajuste del redirect para permitir el acceso a residentes, propietarios y
  conserjes solo en esta pantalla.
- Caso en `funcion_rutas.dart`.
- Registro del datasource, repositorio, casos de uso y bloc en `main.dart`.

## Decisiones

- La pantalla no decide permisos por rol: usa las capacidades y acciones de las
  funciones del dashboard.
- Si el catálogo falla, se usa un fallback por rol para no dejar la pantalla
  inaccesible.
- Los formularios validan lo mínimo y dejan las reglas de negocio al backend.
- Se reutiliza `/api/mis-unidades` para que el residente elija su unidad.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 152 tests, 0 fallos.
- Test nuevo de bloc para carga inicial y creación de visita.
- Test de widget para el buscador de unidades: filtra, selecciona y limpia.

## Pendientes

- Validación visual manual en móvil y escritorio con datos reales.
- Evaluar filtros adicionales de bitácora por unidad y patente.
- Evaluar notificaciones y registro de vehículos frecuentes en una fase
  posterior.
