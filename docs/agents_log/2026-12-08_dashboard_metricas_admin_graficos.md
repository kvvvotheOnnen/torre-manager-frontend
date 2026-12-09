# Dashboard de métricas - Gráficos del administrador

- **Fecha:** 2026-12-08
- **Branch:** `feature/koke/dashboard-metricas/2026-12-08`
- **Repositorio:** `torre_manager_frontend`

## Contexto

Se reemplazaron las tarjetas numéricas del dashboard de administrador por un
bento compacto de gráficos, reutilizando los gráficos existentes de gastos
comunes y reduciendo el scroll vertical.

## Cambios realizados

- Nuevos widgets reutilizables en `core/widgets/charts/`:
  - `DonutChart` con segmentos, centro y leyenda.
  - `LineChart` con puntos, etiquetas, tooltip y resaltado de período.
  - `HorizontalBarChart` para comparaciones y pendientes.
- Refactor de `metricas_gasto_comun_view.dart` para usar los gráficos compartidos.
- Nuevo `MetricasAdminDashboardView` con bento de 2 columnas:
  - gastos comunes con dona, línea de recaudación y comparación;
  - unidades con dona con/sin residentes;
  - votaciones con dona por estado;
  - pendientes con barras horizontales.
- Hero del administrador compactado: se quitaron los stats de módulos.
- Se mantiene el dashboard de conserje con su vista anterior.
- DTO y entidad de métricas ahora incluyen la serie `recaudacion`.
- Pruebas de gráficos, DTO y dashboard administrativo.

## Decisiones de diseño

- No se agregaron paquetes de gráficos; se reutilizan painters existentes.
- Los gráficos usan `RepaintBoundary` y `shouldRepaint` con comparación de datos.
- La distribución bento se activa desde 1050 px y se apila en pantallas menores.
- Residente y conserje no se modifican en esta iteración.

## Verificación

- `flutter analyze`: sin problemas.
- Suite completa frontend: **268 pruebas en verde**.
- Pruebas específicas del dashboard y gráficos: 31 pruebas en verde.

## Ajuste posterior

- “Pendientes de operación” del administrador dejó de usar barras de progreso:
  ahora muestra tarjetas con la cantidad de reservas, paquetes, publicaciones
  y solicitudes de residentes pendientes, porque no existe una meta o límite
  para esas métricas.
- En escritorio las tarjetas se muestran en fila; en móvil se apilan.

## Pendientes

- Rediseñar las métricas del residente en una tarea posterior.
- Validar visualmente en 1440×900 y en un notebook de menor resolución.
