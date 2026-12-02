# 2026-12-02 - Timeout del asistente IA

- Fecha: 2026-12-02
- Branch: feature/koke/asistente-timeout/2026-12-02
- Contexto: la IA respondía, pero el frontend cortaba la petición a los 15s. Las mediciones contra staging mostraron ~70s en frío, ~11.9s en la primera consulta caliente y ~3.7s en la siguiente.

## Cambios realizados

- Se agregó `receiveTimeout` opcional a `ApiClient.post`.
- El asistente de residente usa un timeout de 180s por petición.
- Se mantiene el timeout global de 15s para el resto de la aplicación.
- En el servidor se configuró `OLLAMA_KEEP_ALIVE=-1` para evitar la recarga del modelo y conservar el caché de prompt.

## Decisiones

- Se mantiene el modelo `qwen2.5:7b-instruct` por calidad.
- No se limita la longitud de respuesta.
- El keep-alive permanente consume ~5.3 GB de RAM del servidor y es aceptable.

## Verificación

- `flutter analyze` sin problemas.
- 174 tests OK.
- Build web de staging correcto.
- Mediciones: frío ~70s; caliente 11.9s y 3.7s; caché de prompt de ~963 tokens.

## Pendientes

- Push de `dev` y `main` para desplegar el timeout.
- Probar la página dev después del despliegue.
