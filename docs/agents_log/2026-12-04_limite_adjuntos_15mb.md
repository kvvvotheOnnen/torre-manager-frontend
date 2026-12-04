# 2026-12-04 - Límite de adjuntos de 15 MB

- Fecha: 2026-12-04
- Branch: feature/Namish017/s3-imagenes/2026-12-03
- Contexto: alinear el formulario de Alertas y Noticias con el nuevo límite de 15 MB aceptado por el backend.

## Cambios realizados

- `lib/features/alertas_noticias/presentation/widgets/comunicado_formulario.dart`:
  - `_maximoBytes` pasa a `15 * 1024 * 1024`.
  - El mensaje de error pasa a «El archivo supera el límite de 15 MB.».
- No se modificó ningún otro archivo Dart.

## Decisiones

- El frontend mantiene la validación local para dar feedback inmediato; Laravel sigue siendo la autoridad final.
- No se tocó el flujo de selección ni el envío multipart.
- No se incluyeron en este cambio `AGENTS.md` ni los archivos generados de Flutter, que corresponden a otras tareas.

## Verificación

- `flutter analyze lib/features/alertas_noticias`: sin problemas.
- No se realizó una subida real desde la interfaz para no crear un comunicado de prueba ni notificar residentes.

## Pendientes

- Probar desde la app un PDF cercano a 15 MB y confirmar que llega a S3 y se sirve por CloudFront.
- Confirmar el comportamiento en staging y producción.
