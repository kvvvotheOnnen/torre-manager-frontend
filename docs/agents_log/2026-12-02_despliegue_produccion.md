# 2026-12-02 - Despliegue a producción

- Fecha: 2026-12-02
- Branch: feature/koke/despliegue-produccion/2026-12-02
- Contexto: preparación del despliegue del frontend Flutter Web en el VPS con nginx estático y el Traefik existente de Coolify, usando GitHub Actions.

## Cambios realizados

- Se agregó `deploy/docker-compose.yml` para servir el build con nginx en la red `coolify`.
- Se agregó `deploy/nginx.conf` con fallback SPA, cache de assets y control de cache para el bootstrap y el service worker.
- Se agregó el workflow de despliegue que compila Flutter Web con la URL pública de la API y sincroniza el build al VPS.
- Se actualizaron las imágenes Open Graph/Twitter al dominio público.

## Decisiones

- Dominio único: el frontend se sirve en la raíz y el backend queda bajo `/api`.
- Solo `main` despliega a producción; `dev` no se despliega.
- Los repositorios se mantienen públicos.
- Los refuerzos de seguridad y la migración a S3 quedan para una fase posterior.

## Verificación

- Configuración de Compose, nginx y workflow validada localmente.
- DNS del dominio apunta al VPS.
- Servidor preparado con la estructura de despliegue del frontend.
- Secrets de Actions configurados sin exponer valores.
- Workflow de frontend completado correctamente.
- Build web compilado con la URL pública de la API y desplegado.
- HTTPS, assets y redirección de `www` verificados.
- Login contra la API verificado con los usuarios demo.

## Pendientes

- Sin bloqueos para producción.
- La migración a S3 y los refuerzos de seguridad quedan para una fase posterior.
