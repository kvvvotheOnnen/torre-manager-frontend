# 2026-12-10 - Clonar torres en creación de infraestructura (Frontend)

## Contexto

En el paso 3 del wizard de creación de proyectos, para el tipo Torres, se
agrega la opción de clonar una torre ya completada. El clon conserva toda la
configuración de pisos, unidades y pisos con excepción, dejando el nombre vacío
para que el usuario escriba el de la nueva torre.

Rama: `feature/koke/cambios-infraestructura/2026-12-10`.

## Cambios realizados

- `_AgrupacionPisosForm`:
  - `FocusNode` para el nombre.
  - Método `clonar()` que copia rango de pisos, unidades por piso y excepciones.
- `_PisoExcepcionForm` y `_UnidadExcepcionForm`:
  - Métodos `clonar()` para copia profunda de unidades simples e instalaciones
    extra (tipo, identificador, capacidad y descripción).
- Wizard (`proyecto_wizard_screen.dart`):
  - Botón “Clonar torre” al pie de cada torre.
  - Se habilita solo si la torre tiene nombre único, rango de pisos válido,
    unidades por piso y excepciones válidas.
  - El clon se inserta debajo de la original, queda expandido y recibe el foco
    en el campo nombre.
  - El nombre del clon queda vacío.
- Validación de nombres:
  - Nuevo helper `nombreAgrupacionDuplicado` (trim + case-insensitive).
  - Se aplica al avanzar el paso 3, agregar torre y clonar torre.
  - Test unitario del helper.

## Decisiones de diseño

- No se copian clasificaciones de unidades: dependen de los identificadores de
  la torre original y requerirían remapeo.
- El backend no cambia: el clon es otra agrupación dentro del mismo payload.
- El nombre vacío obliga a completar el nombre antes de avanzar, manteniendo la
  unicidad `(proyecto_id, nombre)` del backend.

## Verificación

- `flutter analyze` sobre superadmin y tests: sin issues.
- `flutter test test/features/superadmin`: 39 pruebas aprobadas.
- `flutter build web --release`: build exitoso.

## Pendientes

- Validar manualmente en staging el flujo de clonación con excepciones y la
  validación de nombres duplicados.
