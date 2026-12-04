# Sincronización de AGENTS.md (Frontend)

- Fecha: 2026-12-04
- Branch: `dev`

## Contexto

Los `AGENTS.md` de la raíz, backend y frontend habían quedado distintos tras
integrar los cambios de almacenamiento S3. El backend contenía la versión más
actualizada, incluyendo la sección de archivos S3 y las reglas del AWS Agent
Toolkit.

## Cambios realizados

- Se copió el `AGENTS.md` del backend a la raíz del monorepo.
- Se copió el mismo contenido al `AGENTS.md` del frontend.
- Los tres archivos quedaron idénticos.

## Verificación

- `diff` entre raíz, backend y frontend: sin diferencias.
- No se modificó código de aplicación ni pruebas.

## Pendientes

- Push manual de `dev` (no realizado por el agente).
