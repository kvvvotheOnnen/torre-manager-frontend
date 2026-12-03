# 2026-12-02 - Merge de conserjes a dev

- Fecha: 2026-12-02
- Branch destino: `dev`
- Branch origen: `feature/koke/separacion-conserjes-multiproyecto/2026-12-02`
- Merge commit: `e15b21b236738a85828c1c75215ef1b4e799939b`
- Respaldo de `dev` previo: tag `backup/dev-pre-conserjes-2026-12-02` en `2fea938`
- Contexto: se integró en `dev` la UI de registro de conserjes, los fallbacks del administrador sin capacidades de residente y el selector multi-proyecto del conserje para probar en staging.

## Cambios realizados

- Merge `--no-ff` de la rama de conserjes sobre `dev`.
- Se conservaron los archivos de staging y el timeout del asistente que ya existían en `dev`.
- No se modificaron dependencias de Flutter.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 181 tests aprobados.
- Build web de staging generado con la URL de la API de staging.
- `git diff --check` sin errores.

## Rollback

- Si el merge no se ha publicado: mantener `dev` en el tag de respaldo.
- Si ya se publicó: revertir el merge con `git revert -m 1 e15b21b236738a85828c1c75215ef1b4e799939b`.
- Como respaldo adicional de staging se puede conservar una copia del directorio `html` anterior.

## Pendientes

- Push manual de `dev` por el usuario.
- Verificar la web de staging y los flujos de conserjes después del despliegue.
