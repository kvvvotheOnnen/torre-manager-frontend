# Bitácora: Lista tipo Operaciones y Exportación PDF en Paquetería y Control de Acceso (Frontend)

- **Fecha**: 2026-12-07
- **Rama**: `feature/martin/mejoras-ui/2026-12-05`

## Contexto y objetivo
Replicar el patrón visual y funcional de la vista **Operaciones** de Marketplace (`GlassCard` con filas compactas, metadatos estructurados, búsqueda multi-criterio y badges de estado) para:
1. **Paquetería (`Retirados`)**: mostrar todos los paquetes retirados del proyecto con descripción, remitente, fecha/hora de retiro, unidad + residente destinatario y nombre de quien retiró.
2. **Control de Acceso (`Visitas pasadas`)**: incorporar una nueva pestaña/vista para administración/conserjería con las visitas pasadas (`Finalizada`, `Vencida`, `Cancelada`) de todos los residentes/propietarios, con filtro por estado y búsqueda por visitante, documento, unidad, residente, patente o fecha.
3. **Exportación PDF**: permitir exportar a PDF los registros actualmente listados/filtrados tanto en Paquetería (`Retirados`) como en Control de Acceso (`Visitas pasadas`).

## Cambios realizados
- **`pubspec.yaml`**:
  - Se añadieron las dependencias `pdf` y `printing`.
- **`lib/core/services/exportador_operaciones_pdf_service.dart`** *(nuevo)*:
  - Servicio compartido para construir documentos PDF A4 paginados (`pw.MultiPage` + `pw.TableHelper.fromTextArray`) y compartirlos/descargarlos mediante `Printing.sharePdf`.
  - Incluye encabezado institucional con título del módulo, proyecto, fecha/hora de emisión, filtros activos, total de registros y numeración de páginas.
- **Paquetería**:
  - `lib/features/paqueteria/domain/entities/paquete.dart` y `lib/features/paqueteria/data/models/paquete_dto.dart`: soporte para `residenteNombre` (`residente_nombre`) y mapeo de `unidad_identificador`.
  - `lib/features/paqueteria/presentation/widgets/operacion_paquete_tile.dart` *(nuevo)*: fila compacta estilo Operaciones con descripción + remitente, badge `Retirado`, fecha de retiro, unidad + residente y `Retirado por` destacado.
  - `lib/features/paqueteria/presentation/widgets/selector_estado_paquete.dart`: mantiene el badge con el conteo de pendientes; la pestaña `Retirados` ya no muestra contador.
  - `lib/features/paqueteria/presentation/widgets/paquete_detalle_dialog.dart`: visualización del destinatario cuando está disponible.
  - `lib/features/paqueteria/presentation/screens/paqueteria_gestion_screen.dart`: la vista `Retirados` ahora renderiza un `GlassCard` con `OperacionPaqueteTile`, amplía la búsqueda a residente/quien retiró/fecha de retiro e incluye el botón `Exportar PDF`.
- **Control de Acceso**:
  - `lib/core/config/app_config.dart`: constante `controlAccesoVisitasPasadasPath = '$controlAccesoBasePath/visitas-pasadas'`.
  - `lib/features/control_acceso/data/datasources/control_acceso_remote_data_source.dart`, `domain/repositories/control_acceso_repository.dart`, `data/repositories/control_acceso_repository_impl.dart` y `domain/usecases/listar_visitas_pasadas_usecase.dart` *(nuevo)*: integración con `GET /api/control-acceso/visitas-pasadas`.
  - `lib/features/control_acceso/presentation/bloc/control_acceso_bloc.dart` y `lib/main.dart`: incorporación de `visitasPasadas` al estado del BLoC y carga conjunta cuando el usuario posee permiso de bitácora.
  - `lib/features/control_acceso/presentation/widgets/operacion_visita_tile.dart` *(nuevo)*: fila compacta `OperacionVisitaTile` con badges semánticos (`Finalizada`, `Vencida`, `Cancelada`) y diálogo `VisitaPasadaDetalleDialog`.
  - `lib/features/control_acceso/presentation/screens/control_acceso_screen.dart`: nueva vista `Visitas pasadas` con buscador, chips de estado (`Todos los estados`, `Finalizada`, `Vencida`, `Cancelada`), botón `Exportar PDF` y contenedor `GlassCard` con filas `OperacionVisitaTile`.
- **Tests**:
  - `test/features/paqueteria/paquete_dto_test.dart`
  - `test/features/paqueteria/operacion_paquete_tile_test.dart` *(nuevo)*
  - `test/features/control_acceso/control_acceso_bloc_test.dart`
  - `test/features/control_acceso/operacion_visita_tile_test.dart` *(nuevo)*

## Decisiones de diseño
- Se reutilizó la estructura visual exacta de `OperacionPublicacionTile` de Marketplace (`GlassCard(padding: EdgeInsets.zero)` con divisores `Divider(height: 1)` y filas compactas con `Wrap` de 3 columnas de metadatos) para mantener consistencia en toda la aplicación.
- La generación de PDF se realiza en el cliente con `pdf` + `printing` a partir de la lista filtrada en memoria, garantizando que el documento exportado refleje exactamente la búsqueda y los filtros activos del usuario sin requerir endpoints adicionales ni plantillas Blade en el backend.

## Verificación ejecutada
- `flutter analyze` y `flutter test test/features/paqueteria test/features/control_acceso`.

## Ajustes de espaciado (2026-12-07)
- La vista `Visitas pasadas` agrega `AppSpacing.md` entre el buscador, los chips de estado y la lista, para que sus bordes no queden pegados.

## Pendientes
- Ninguno.
