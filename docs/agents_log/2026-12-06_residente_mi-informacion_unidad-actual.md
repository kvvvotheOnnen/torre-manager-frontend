# 2026-12-06 · Mi Información: solo unidad actual en "Unidades vinculadas"

- **Rama:** `merge-test-mejoras-ui-dev-`
- **Módulo:** Residente · Mi Información
- **Alcance:** frontend (sin cambios de backend)

## Contexto

La sección "Unidades vinculadas" mostraba todas las unidades del residente
(actuales e históricas) y un subtítulo con el conteo `"X activas · Y históricas"`.
Se solicitó mostrar exclusivamente la unidad actual.

## Cambios realizados

- `lib/features/residente/domain/entities/mi_informacion.dart`:
  `unidadPrincipal` ahora devuelve solo la primera unidad con `esActual == true`
  y `null` si no hay ninguna; ya no cae a una unidad histórica.
- `lib/features/residente/presentation/screens/mi_informacion_screen.dart`:
  `_UnidadesSection` recibe la unidad principal (no la lista). Se eliminó el
  ordenamiento y el conteo de activas/históricas. Subtítulo "Unidad actual" y
  estado vacío "No tienes una unidad activa".
- `lib/features/residente/presentation/widgets/unidad_vinculada_card.dart`:
  se quitó la lógica de "Histórico" y el chip "Hasta". La tarjeta muestra estado
  "Actual" y conserva vínculo, "Desde …" y "Vigente".
- La credencial del residente deja de mostrar una unidad histórica: si no hay
  unidad activa muestra "SIN UNIDAD".
- `test/features/residente/mi_informacion_screen_test.dart`: se agregó una unidad
  histórica al escenario y un caso sin unidad activa. Se verifica que la histórica
  no se renderiza y que aparece el estado vacío y "SIN UNIDAD".

## Decisiones

- Frontend-only. El endpoint `GET /api/residente/mi-informacion` sigue enviando el
  historial con `es_actual`; el cliente lo ignora. Es el único consumidor de ese
  payload, así que no hay efectos colaterales.
- Si hubiese más de una unidad activa, se muestra solo la principal (primera con
  `es_actual = true`).

## Verificación

- `dart format` sobre los archivos modificados.
- `flutter analyze`: **No issues found!**
- `flutter test`: **241 pruebas aprobadas.**

## Pendientes

- Validación visual en la app real (escritorio y móvil).
- Commit/push según corresponda y merge a `dev` cuando se autorice.
