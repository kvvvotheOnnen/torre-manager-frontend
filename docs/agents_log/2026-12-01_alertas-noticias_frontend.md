# Módulo Alertas y Noticias — Frontend

- **Fecha:** 2026-12-01
- **Branch:** `feature/martin/control-acceso-notificaciones/2026-11-24`
- **Módulo:** `alertas_noticias`

## Contexto

Se implementó la pantalla de alertas y noticias para residentes y la vista de gestión para administradores. Se reutilizó `ShellFunciones` para mantener sidebar, topbar y navegación consistentes con el resto de módulos.

Requisitos aplicados:

- La lectura de noticias se registra automáticamente en el backend al abrirlas; no existe botón “Confirmar lectura”.
- Los residentes no ven la cantidad de lectores ni métricas de lectura. Solo los gestores ven el progreso.

## Cambios

### Dominio y datos

- `lib/features/alertas_noticias/domain/entities`: `Comunicado`, enums de tipo, categoría, destinatarios y estado, `MetricasLectura`, `AdjuntoComunicado`.
- `lib/features/alertas_noticias/domain/repositories/comunicados_repository.dart`.
- Casos de uso para listar alertas, noticias e historial, crear, resolver y eliminar.
- `lib/features/alertas_noticias/data/models/comunicado_dto.dart`.
- `lib/features/alertas_noticias/data/datasources/comunicados_remote_data_source.dart`.
- `lib/features/alertas_noticias/data/repositories/comunicados_repository_impl.dart`.

### Presentación

- `lib/features/alertas_noticias/presentation/bloc/comunicados_bloc.dart`.
- `lib/features/alertas_noticias/presentation/screens/alertas_noticias_screen.dart`.
- Widgets:
  - `comunicado_card.dart`: alerta urgente con opción de ocultar en sesión, noticia con categoría, fecha y adjunto.
  - `comunicado_historial_card.dart`: estado, progreso de lectura y acciones de gestión.
  - `comunicado_formulario.dart`: formulario de publicación con selector de tipo, audiencia, categoría, mensaje y adjunto.
- Utilidades de formato de fecha y estilos por tipo, categoría y estado.

### Navegación y configuración

- Ruta nueva `/alertas-noticias`.
- `AppRoutes.alertasNoticias` y `GoRoute` en `app_router.dart`.
- Caso en `funcion_rutas.dart`.
- Mapeo desde el dashboard administrativo y desde notificaciones.
- Paths de API en `AppConfig`.
- Bloc, datasource y repositorio registrados en `main.dart`.
- Dependencia `url_launcher` agregada para abrir adjuntos.

### Funcionalidad

- Residentes: alertas activas arriba, filtros Todas/Comunidad/Mantenimiento/Seguridad, noticias sin métricas y sin botón de confirmación.
- Administradores: pestañas Tablero y Gestión, formulario de publicación, historial con progreso, resolución de alertas y eliminación de noticias con confirmación.
- Alertas ocultables solo en la sesión local.
- Adjuntos PDF/JPG/PNG hasta 5 MB.

## Decisiones

- Se usó una ruta top-level para evitar el guard de “próximamente” de `/admin/modulos`.
- La confirmación de lectura es automática y silenciosa para el residente.
- Las métricas se ocultan a residentes, aunque el backend las envíe como `null`.
- El formulario limpia sus campos cuando la publicación fue exitosa.

## Verificación

- `flutter analyze`: **No issues found**.
- `flutter test test/features/alertas_noticias/comunicados_bloc_test.dart`: 9/9 aprobados.
- `flutter test`: **149 tests aprobados, 0 fallos**.

## Pendientes

- Aplicar las migraciones del backend en el entorno local con autorización.
- Validación visual manual con administrador, conserje, propietario y residente.
- Configurar notificaciones push/email si se requiere fuera de la app.
