# 2026-12-10 - Mi información con todas las unidades vigentes (Frontend)

## Contexto

Task 28. Rama: `feature/koke/estado-huerfano/2026-12-10` (el usuario pidió
incluirla en la misma rama que la task 26).
Mi información mostraba solo la primera unidad vigente; un propietario con
varias unidades no veía las demás.

## Cambios realizados

- `MiInformacion.unidadesVigentesEn(proyectoId)`: vínculos actuales del proyecto
  activo (o todos si no hay proyecto).
- `MiInformacionScreen` lee el proyecto activo de `TenantBloc` y pasa la lista.
- `UnidadVinculadaCard` recibe `unidades` y muestra una sola card con una fila
  por unidad (separadas por divisor), según lo pedido por el usuario.
- `CredencialResidenteCard`: "Unidad"/"Unidades" con los identificadores
  unidos; estado ACTIVA si hay al menos una vigente.
- Subtítulo de la sección: "Unidad actual" o "N unidades actuales".

## Decisiones de diseño

- Se filtra por proyecto activo: las unidades de otros proyectos se ven al
  cambiar de proyecto con el selector.
- Votaciones: se mantiene un voto por persona (decisión del usuario).

## Verificación

- `flutter analyze`: sin issues. `flutter test`: 314 OK.
- Nuevo caso en `mi_informacion_screen_test.dart`: dos unidades en la misma
  card, excluye histórica y de otro proyecto. Se agregó `TenantBloc` al montaje
  del test.

## Pendientes

- Prueba manual con un propietario de dos unidades. Push (manual).
