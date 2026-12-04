# Torres colapsables y validación al agregar

- Fecha: 2026-12-04
- Branch: `feature/kvvvotheOnnen/torres-colapsables-validacion/2026-12-04`

## Contexto

En la creación de proyectos tipo torres, cada torre nueva se agregaba manteniendo
todas las anteriores expandidas. Esto hacía que el formulario creciera demasiado
y obligaba a desplazarse mucho para crear torres adicionales. Además, el botón
"Agregar" no validaba los datos de las torres existentes.

## Cambios realizados

- Wizard de creación (`proyecto_wizard_screen.dart`):
  - Se agregó estado de expansión por torre (`expandido`).
  - Mientras se crea una torre, las anteriores se colapsan y solo la nueva queda
    expandida.
  - Cada torre colapsada muestra en su cabecera el nombre y un resumen con rango
    de pisos, unidades por piso y cantidad de pisos con excepción.
  - Al expandir manualmente una torre, las demás se colapsan.
  - El botón "Agregar" valida todas las torres existentes antes de crear una
    nueva: nombre, piso desde, piso hasta, unidades por piso y pisos con
    excepción.
  - Si hay un error, se expande la torre afectada y se muestra un mensaje sin
    crear la nueva torre.
  - Al eliminar la torre expandida, se expande automáticamente la última torre
    restante.
  - La validación del paso de estructura ahora revisa manualmente todas las
    torres, incluidas las colapsadas, antes de usar `Form.validate()`.

## Decisiones de diseño

- El comportamiento colapsable se habilitó solo para `TipoCondominio.torres`.
  Edificio y mixto mantienen su comportamiento anterior.
- Se validan todas las torres, no solo la activa, para evitar que una torre
  colapsada quede con datos inválidos ocultos.
- No se requirieron cambios de backend ni migraciones.

## Verificación

- `flutter analyze lib/features/superadmin`: sin issues.
- `flutter test`: 195 pruebas aprobadas.
- Verificación manual pendiente en dispositivo/emulador.

## Pendientes

- Prueba manual del flujo completo de creación de torres.
- Push manual de la rama (no realizado por el agente).
