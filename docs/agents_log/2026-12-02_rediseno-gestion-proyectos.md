# 2026-12-02 - Rediseño del panel de gestión de proyectos

- Fecha: 2026-12-02
- Branch: feature/koke/rediseno-creacion-proyecto/2026-12-02
- Contexto: el panel de proyectos del superadmin era una lista con AppBar propio y no compartía el shell visual de los dashboards. Se pidió el mismo panel lateral, los módulos exclusivos del rol y proyectos en cards con información relevante, sin cambios de backend.

## Cambios realizados

- Se creó `superadmin_modulos.dart` con el catálogo compartido de módulos del superadmin y su ruta, listo para agregar nuevos módulos.
- Se creó `superadmin_shell.dart` con `AppShell`, sidebar/drawer, sección Panel, módulos de administración y `AppTopBar`.
- Se rediseñó `ProyectosScreen`:
  - hero con totales de proyectos, unidades y accesorias;
  - botón “Nuevo proyecto”;
  - grid responsive de cards;
  - estado vacío con acción y refresco.
- Se creó `proyecto_card.dart` con nombre, descripción, agrupaciones, unidades, accesorias y acción de apertura.
- Se integró `AdministradoresScreen` en el mismo shell, con encabezado y botón de alta.
- `DashboardScreen` ahora consume el catálogo compartido de módulos.
- Se actualizó el título de la ruta de proyectos a “Gestión de proyectos”.
- No se modificaron endpoints, entidades de dominio, BLoC, repositorios ni lógica de creación/edición.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 176 tests aprobados, incluidos dos tests de la card a escala de texto 1.3 con descripción corta y larga.
- `flutter build web --release --dart-define=API_BASE_URL=https://dev.torremanager.online --base-href /`: build correcto.
- `dart format` aplicado a los archivos modificados.
- `git diff --check`: sin errores.

## Ajuste posterior de las cards

- Se eliminó la altura fija del grid y el `Spacer` interno de la card.
- Las cards ahora usan `Column(mainAxisSize: MainAxisSize.min)` y el grid pasó a un `Wrap` responsive, por lo que cada tarjeta crece según su contenido.
- El encabezado se compactó: icono, título y descripción en la misma fila, con los conteos y el pie debajo.
- Se redujo el padding vertical.
- La prueba de la card ahora usa altura automática y cubre descripciones cortas y largas a escala de texto 1.3.

## Pendientes

- Revisión visual manual en 360, 768 y 1280 px.
- Push manual de la rama.
