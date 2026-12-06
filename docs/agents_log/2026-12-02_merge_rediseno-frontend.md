# 2026-12-02 - Merge del rediseño de frontend a dev

- Fecha: 2026-12-02
- Branch destino: `dev`
- Branch origen: `feature/koke/rediseno-creacion-proyecto/2026-12-02`
- Merge commit: `d1a16cc03aa8a451546eb7678030fd2a5b585ad1`
- Respaldo de `dev` previo: tag `backup/dev-pre-conserjes-2026-12-02` en `2fea938`
- Contexto: se integró en `dev` el rediseño del wizard de creación de proyecto, el panel de gestión de proyectos y el ajuste de cards, manteniendo los cambios de conserjes que ya estaban en la rama.

## Cambios realizados

- Merge `--no-ff` de la rama de rediseño sobre `dev`.
- Se conservaron los cambios de conserjes, staging y timeout ya presentes en `dev`.
- No se agregaron dependencias ni cambios de backend.
- Se mantiene el catálogo compartido de módulos del superadmin y el shell común para Proyectos y Administradores.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 183 tests aprobados, incluyendo conserjes, wizard de proyecto y cards.
- `flutter build web --release --dart-define=API_BASE_URL=https://dev.torremanager.online --base-href /`: build correcto.
- `git diff --check`: sin errores.

## Rollback

- Si el merge no se ha publicado: mantener `dev` en el tag de respaldo.
- Si ya se publicó: revertir el merge con `git revert -m 1 d1a16cc03aa8a451546eb7678030fd2a5b585ad1`.

## Pendientes

- Push manual de `dev` por el usuario.
- Verificar staging después del despliegue.
