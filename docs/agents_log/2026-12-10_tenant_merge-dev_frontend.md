# 2026-12-10 - Merge de alternar proyecto y solicitud de unidad a dev (Frontend)

## Contexto

Integración a `dev` de la rama `feature/koke/alternar-proyecto-dashboard/2026-12-10`,
validada en local. Merge `--no-ff` sin conflictos: `dev` no había avanzado.

## Alcance

- Task 24: alternar entre proyectos desde el dashboard.
- Task 25: arrendatario con un solo arriendo y sin acceso tras liberar.
- Task 26: pantalla del residente sin unidad vinculada.
- Task 27: paquetería por capacidad y solo unidades vigentes.
- Task 28: Mi información con todas las unidades vigentes.
- Aviso de carnet antes de marcar el retiro de un paquete.
- Task 29: un propietario solicita otra unidad desde la app.
- Sin migraciones ni dependencias nuevas.

## Referencias

- `dev` pre-merge: `d7858b3aca3ddc405cc922261d082e8bb92a5f65`
- Merge en `dev`: `674909a1f4bbf649ca2f91cb2fe33c0e930156f8`
- Rama de respaldo local: `backup/dev-pre-alternar-proyecto-2026-12-10`

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 327 pruebas aprobadas.
- El contenido de `dev` tras el merge es idéntico al de la rama (43 archivos).

## Rollback

- Código: `git revert -m 1 674909a1f4bbf649ca2f91cb2fe33c0e930156f8` sobre `dev` y push; si aún no se ha
  pusheado, `git reset --hard backup/dev-pre-alternar-proyecto-2026-12-10`.
- Base de datos: no requiere acciones (no hay migraciones).

## Pendientes

- Push manual de la rama de feature y luego de `dev` (dispara staging).
- Validar en staging los cambios de autorización (arrendatario único, acceso
  tras liberar, paquetería por capacidad) con datos reales.
