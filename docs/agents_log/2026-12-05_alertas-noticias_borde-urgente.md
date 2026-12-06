# 2026-12-05 - Alertas y noticias: borde de alertas urgentes

- Fecha: 2026-12-05
- Branch: `feature/Namish017/s3-imagenes/2026-12-03`
- Módulo: Alertas y noticias

## Contexto

Las tarjetas de alertas urgentes mostraban el borde cortado en las esquinas. El contenedor interno dibujaba un `Border.all` rectangular, pero estaba envuelto por un `ClipRRect` con radio de 20 px, que recortaba el contorno en las esquinas.

## Cambios

Archivo modificado: `lib/features/alertas_noticias/presentation/widgets/comunicado_card.dart`.

En el método `_alerta`:

- Se reemplazó el `ClipRRect` exterior por un `Container` con `clipBehavior: Clip.antiAlias`.
- El `BoxDecoration` ahora incluye `borderRadius: AppRadii.lgAll` además del color y el borde existentes.
- El clip recorta únicamente el contenido y la barra roja lateral; el borde se pinta completo sobre el contorno redondeado.
- Se mantuvieron intactos el color, la barra de acento, el contenido, el adjunto y el layout.

## Decisión

Se resolvió en el mismo widget de la tarjeta, sin tocar la lógica de alertas, el backend ni otros tipos de comunicado. El radio usado es el mismo que ya tenía el `ClipRRect` (`AppRadii.lgAll`).

## Verificación

- `dart format lib/features/alertas_noticias/presentation/widgets/comunicado_card.dart`: ejecutado.
- `flutter analyze lib/features/alertas_noticias`: **No issues found!**.
- `flutter test test/features/alertas_noticias`: **9 pruebas aprobadas**.
- No se hizo commit ni push.

## Pendientes

- Validación visual en la app real para confirmar que el borde se ve completo en las cuatro esquinas, tanto en tema oscuro como claro.
