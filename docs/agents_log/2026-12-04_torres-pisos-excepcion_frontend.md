# Pisos con excepción en proyectos tipo Torres (Frontend)

- Fecha: 2026-12-04
- Branch: `feature/kvvvotheOnnen/torres-pisos-excepcion/2026-12-04`

## Contexto

La creación de proyectos tipo "edificio" permitía definir pisos con excepción para
reemplazar la generación automática de unidades por unidades manuales simples o
instalaciones extra. La misma lógica no estaba disponible para proyectos tipo
"torres", aunque el backend ya la soporta para toda agrupación que no sea manzana.

## Cambios realizados

- Wizard de creación (`proyecto_wizard_screen.dart`):
  - Se habilitó la sección "Pisos con excepción" en cada tarjeta de torre.
  - La recolección de instalaciones extra desde excepciones ahora recorre las
    torres cuando el proyecto es de tipo torres y el edificio cuando es de tipo
    edificio.
  - La validación de excepciones se generalizó para todos los formularios con
    excepciones y los mensajes incluyen el nombre de la agrupación.
  - El identificador sugerido de una unidad excepcional usa la base de la
    agrupación: nombre de la torre para torres y "Unidad" para edificio.
  - El nombre de la torre refresca la vista para mantener actualizados los
    identificadores sugeridos.
- Proyectos de tipo mixto quedan fuera del alcance: sus torres no muestran la
  sección de excepciones.
- Tests: se agregó un caso en `generador_unidades_clasificables_test.dart` para
  una torre con piso excepcional, verificando la base del identificador.

## Decisiones de diseño

- No se modificó la persistencia: el modelo, el DTO y el data source ya enviaban
  `pisos_excepcion` para cualquier agrupación.
- No se alteró el orden de generación del backend: las unidades automáticas se
  generan primero y las unidades simples de excepción se agregan al final. Los
  tests se ajustaron a ese comportamiento existente.
- La pantalla de edición de proyecto no se modificó; el alcance fue solo la
  creación.

## Verificación

- `flutter analyze lib/features/superadmin test/features/superadmin`: sin issues.
- `flutter test` de `generador_unidades_clasificables_test.dart` y
  `definicion_agrupacion_test.dart`: 9 pruebas aprobadas.

## Pendientes

- Validación manual del wizard en dispositivos móvil y web.
- Push manual de la rama (no realizado por el agente).
