# 2026-12-09 — Merge de reservas y métricas a dev (frontend)

- **Fecha:** 2026-12-09
- **Rama:** `dev`
- **Rama integrada:** `feature/koke/merge-reservas-metricas/2026-12-09`

## Contexto

Se integró la rama de merge de reservas y métricas en `dev`. Antes del merge
se creó la etiqueta local `backup/dev-pre-merge-reservas-metricas-2026-12-09`
apuntando al estado previo de `dev`.

## Merge

- `dev` era ancestro de la rama integrada; no hubo conflictos.
- Se usó `--no-ff` para conservar un commit de merge explícito.
- `origin/dev` no tenía commits nuevos al momento del merge.
- No se realizó push.

## Verificación

- `git diff feature/koke/merge-reservas-metricas/2026-12-09..HEAD`: sin
  diferencias de contenido.
- Árbol de trabajo limpio.
- `flutter analyze`: sin observaciones.
- `flutter test`: 279 pruebas aprobadas.

## Reversión

Si fuera necesario revertir después de un push:

```bash
git revert -m 1 <sha_del_merge>
```

## Pendientes

- Push manual de `dev`.
- Validar el flujo completo con backend y Transbank en integración.
