# Dashboard de conserje - Layout y nuevas métricas

- **Fecha:** 2026-12-08
- **Branch:** `feature/koke/dashboard-metricas/2026-12-08`
- **Repositorio:** `torre_manager_frontend`

## Contexto

Se corrigió la alineación vertical del dashboard de conserje y se igualó su
disposición al bento del administrador. Además se incorporaron solicitudes de
vinculación, control de acceso y marketplace.

## Cambios realizados

- El contenido del conserje ahora usa `AppContent` con alineación superior,
  igual que administrador.
- Layout bento:
  - tarjeta grande izquierda de pendientes de gestión;
  - columna derecha con unidades y control de acceso;
  - tarjeta full-width de marketplace.
- Pendientes de gestión:
  - paquetes sin retirar;
  - reservas por aprobar;
  - solicitudes de vinculación.
- Control de acceso:
  - visitas esperadas hoy;
  - accesos abiertos.
- Marketplace:
  - dona de publicaciones por aprobar vs disponibles.
- Se extrajo `MetricasBarrasCard` reutilizable.
- DTO y entidades actualizados con los nuevos campos.
- Pruebas de escritorio y móvil actualizadas.

## Decisiones de diseño

- Se reutilizan `MetricasUnidadesCard`, `DonutChart` y `HorizontalBarChart`.
- Se mantiene una altura compacta de ~400 px para la fila principal y ~230 px
  para marketplace.
- El dashboard de residente no se modifica.

## Verificación

- `flutter analyze`: sin problemas.
- Suite completa frontend: **269 pruebas en verde**.
- Pruebas del dashboard de conserje sin overflow en escritorio y móvil.

## Ajuste posterior

- La métrica de marketplace se centra dentro de su tarjeta full-width usando
  `Center` + `ConstrainedBox`, para que no quede apegada al borde izquierdo.
- La leyenda de marketplace ahora es compacta: el valor queda junto a su
  etiqueta, sin empujarlo al extremo derecho.
- El centro de la dona muestra el total con la etiqueta corta `total` para
  evitar que el texto se superponga con el anillo.
- “Pendientes de gestión” dejó de usar barras de progreso: ahora usa tarjetas
  con la cantidad, porque no existe una meta o límite para esas métricas.
  En escritorio se muestran tres tarjetas en fila; en móvil, tres filas
  compactas.

## Pendientes

- Rediseño del dashboard de residente.
