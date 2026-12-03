# Frontend - Eliminación del módulo Personas externas para oficios

- **Fecha:** 2026-12-03
- **Branch:** `feature/koke/administracion-instalaciones-extra/2026-12-03`
- **Contexto:** El módulo global "Personas externas para oficios" se elimina porque su propósito queda cubierto por "Servicios recomendados".

## Cambios realizados

- `ModuloGeneral`: se elimina el caso `personasExternasOficios` y sus mapeos de valor de API y etiqueta.
- `admin_dashboard_screen.dart`: se elimina el mapeo de ícono para `personas_externas_oficios`.
- Los formularios de creación y edición de proyecto usan `ModuloGeneral.values`, por lo que el módulo deja de mostrarse automáticamente.

## Integridad del cambio

- No existía pantalla, ruta, servicio, entidad ni caso de uso asociado al módulo.
- No hay listas hardcodeadas adicionales; el dashboard admin consume el catálogo del backend.
- Los proyectos con el ID obsoleto en `modulos_deshabilitados` lo ignoran al parsear porque `moduloGeneralFromString` devuelve `null` y el DTO lo descarta.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: 183 tests aprobados.
- Búsqueda final: sin referencias al módulo en `lib/` ni en `test/`.

## Pendientes

- Integrar junto con el backend y pushear a `dev` para validar en staging.
