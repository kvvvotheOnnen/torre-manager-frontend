# 2026-12-09 — Merge de bloqueo de días a dev (frontend)

- **Fecha:** 2026-12-09
- **Rama:** `dev`
- **Rama integrada:** `feature/koke/reservas-bloqueo-dias/2026-12-09`

## Contexto

Se integraron en `dev` las vistas de bloqueo de días, el historial de bloqueos,
la reorganización de instalaciones extra en el sidebar y la herencia de
bloqueos para el conserje.

Antes del merge se creó la etiqueta local:

`backup/dev-pre-merge-reservas-bloqueo-dias-2026-12-09`

## Merge

- `dev` era ancestro de la rama integrada.
- Sin conflictos.
- Se usó `--no-ff` para conservar un commit de merge explícito.
- No se hizo push.

## Verificación

- `git diff feature/koke/reservas-bloqueo-dias/2026-12-09..HEAD`: sin
  diferencias de contenido.
- Árbol de trabajo limpio.
- `flutter analyze`: sin observaciones.
- `flutter test`: 288 pruebas aprobadas.

## Despliegue pendiente

- Al hacer push de `dev`, el workflow de staging desplegará el frontend.
- No hay nuevas variables de entorno para esta funcionalidad.

## Reversión

```bash
git reset --hard backup/dev-pre-merge-reservas-bloqueo-dias-2026-12-09
```

Después de un push, usar `git revert -m 1 <sha_del_merge>`.
