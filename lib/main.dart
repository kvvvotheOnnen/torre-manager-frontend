import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/network/api_client.dart';
import 'core/network/dio_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/token_storage.dart';
import 'core/tenant/proyecto_activo_store.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_typography.dart';
import 'core/theme/theme_mode_controller.dart';
import 'core/widgets/app_error_view.dart';
import 'core/widgets/app_scroll_view.dart';
import 'features/asistente/data/datasources/asistente_admin_remote_data_source.dart';
import 'features/asistente/data/datasources/asistente_remote_data_source.dart';
import 'features/asistente/data/repositories/asistente_admin_repository_impl.dart';
import 'features/asistente/data/repositories/asistente_repository_impl.dart';
import 'features/asistente/domain/usecases/consultar_asistente_use_case.dart';
import 'features/asistente/domain/usecases/eliminar_documento_use_case.dart';
import 'features/asistente/domain/usecases/obtener_documento_use_case.dart';
import 'features/asistente/domain/usecases/subir_documento_use_case.dart';
import 'features/asistente/presentation/bloc/asistente_admin_bloc.dart';
import 'features/asistente/presentation/bloc/asistente_bloc.dart';
import 'features/auth/domain/entities/usuario.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/cambio_unidad_residente/data/datasources/cambio_unidad_residente_remote_data_source.dart';
import 'features/cambio_unidad_residente/data/repositories/cambio_unidad_residente_repository_impl.dart';
import 'features/cambio_unidad_residente/domain/usecases/anexar_residente_usecase.dart';
import 'features/cambio_unidad_residente/domain/usecases/liberar_unidad_usecase.dart';
import 'features/cambio_unidad_residente/domain/usecases/listar_historial_cambio_unidad_usecase.dart';
import 'features/cambio_unidad_residente/domain/usecases/listar_ocupantes_usecase.dart';
import 'features/cambio_unidad_residente/domain/usecases/listar_residentes_sin_unidad_usecase.dart';
import 'features/cambio_unidad_residente/domain/usecases/listar_unidades_cambio_unidad_usecase.dart';
import 'features/cambio_unidad_residente/domain/usecases/mover_residente_usecase.dart';
import 'features/cambio_unidad_residente/presentation/bloc/cambio_unidad_residente_bloc.dart';
import 'features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'features/dashboard/domain/usecases/obtener_modulos_dashboard_usecase.dart';
import 'features/dashboard/presentation/bloc/modulos_dashboard_bloc.dart';
import 'features/dashboard/data/datasources/funciones_dashboard_remote_data_source.dart';
import 'features/dashboard/data/datasources/metricas_dashboard_remote_data_source.dart';
import 'features/dashboard/data/repositories/funciones_dashboard_repository_impl.dart';
import 'features/dashboard/data/repositories/metricas_dashboard_repository_impl.dart';
import 'features/dashboard/domain/usecases/obtener_funciones_dashboard_usecase.dart';
import 'features/dashboard/domain/usecases/obtener_metricas_dashboard_usecase.dart';
import 'features/dashboard/domain/usecases/obtener_resumen_dashboard_residente_usecase.dart';
import 'features/dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import 'features/dashboard/presentation/bloc/metricas_dashboard_bloc.dart';
import 'features/dashboard/presentation/bloc/resumen_residente_bloc.dart';
import 'features/gastos_comunes/data/datasources/gastos_comunes_remote_data_source.dart';
import 'features/gastos_comunes/data/repositories/gastos_comunes_repository_impl.dart';
import 'features/gastos_comunes/domain/usecases/generar_boletas_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/crear_multa_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/eliminar_multa_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/guardar_configuracion_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/guardar_periodo_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/iniciar_pago_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/listar_historial_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/listar_historial_multas_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/listar_multas_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/listar_pagos_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/listar_unidades_multa_usecase.dart';
import 'features/gastos_comunes/domain/usecases/obtener_configuracion_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/obtener_estado_cuenta_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/obtener_metricas_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/obtener_periodo_gasto_comun_usecase.dart';
import 'features/gastos_comunes/presentation/bloc/boletas_gasto_comun_bloc.dart';
import 'features/gastos_comunes/presentation/bloc/configuracion_gasto_comun_bloc.dart';
import 'features/gastos_comunes/presentation/bloc/metricas_gasto_comun_bloc.dart';
import 'features/gastos_comunes/presentation/bloc/multas_gasto_comun_bloc.dart';
import 'features/gastos_comunes/presentation/bloc/pagos_gasto_comun_admin_bloc.dart';
import 'features/reportes/data/datasources/reportes_remote_data_source.dart';
import 'features/reportes/data/repositories/reportes_repository_impl.dart';
import 'features/reportes/domain/usecases/descargar_reporte_diario_usecase.dart';
import 'features/reportes/domain/usecases/descargar_reporte_pagos_guardado_usecase.dart';
import 'features/reportes/domain/usecases/exportar_pagos_gasto_comun_usecase.dart';
import 'features/reportes/domain/usecases/generar_historial_gasto_comun_unidad_usecase.dart';
import 'features/reportes/domain/usecases/listar_unidades_reporte_usecase.dart';
import 'features/reportes/domain/usecases/listar_reportes_pagos_guardados_usecase.dart';
import 'features/reportes/domain/usecases/generar_reporte_diario_usecase.dart';
import 'features/reportes/domain/usecases/listar_reportes_diarios_usecase.dart';
import 'features/reportes/domain/usecases/previsualizar_reporte_diario_usecase.dart';
import 'features/reportes/presentation/bloc/historial_gasto_comun_unidad_bloc.dart';
import 'features/reportes/presentation/bloc/reportes_diarios_bloc.dart';
import 'features/infraestructura/data/datasources/infraestructura_remote_data_source.dart';
import 'features/infraestructura/data/repositories/infraestructura_repository_impl.dart';
import 'features/infraestructura/domain/usecases/asignar_unidad_accesoria_usecase.dart';
import 'features/infraestructura/domain/usecases/crear_unidad_accesoria_usecase.dart';
import 'features/infraestructura/domain/usecases/crear_unidades_accesorias_en_lote_usecase.dart';
import 'features/infraestructura/domain/usecases/obtener_arbol_infraestructura_usecase.dart';
import 'features/infraestructura/domain/usecases/obtener_proyecto_del_usuario_usecase.dart';
import 'features/infraestructura/domain/usecases/registrar_agrupacion_en_cascada_usecase.dart';
import 'features/infraestructura/presentation/bloc/infraestructura_bloc.dart';
import 'features/superadmin/data/datasources/superadmin_remote_data_source.dart';
import 'features/superadmin/data/repositories/superadmin_repository_impl.dart';
import 'features/superadmin/domain/usecases/actualizar_proyecto_usecase.dart';
import 'features/superadmin/domain/usecases/crear_administrador_usecase.dart';
import 'features/superadmin/domain/usecases/crear_proyecto_usecase.dart';
import 'features/superadmin/domain/usecases/descartar_proyecto_borrador_usecase.dart';
import 'features/superadmin/domain/usecases/eliminar_proyecto_usecase.dart';
import 'features/superadmin/domain/usecases/guardar_paso_proyecto_usecase.dart';
import 'features/superadmin/domain/usecases/iniciar_proyecto_borrador_usecase.dart';
import 'features/superadmin/domain/usecases/listar_administradores_usecase.dart';
import 'features/tenant/domain/usecases/listar_mis_proyectos_usecase.dart';
import 'features/superadmin/domain/usecases/listar_proyectos_usecase.dart';
import 'features/superadmin/domain/usecases/obtener_proyecto_usecase.dart';
import 'features/superadmin/presentation/bloc/administradores_bloc.dart';
import 'features/superadmin/presentation/bloc/proyecto_wizard_bloc.dart';
import 'features/residente/data/datasources/residente_remote_data_source.dart';
import 'features/residente/data/repositories/residente_repository_impl.dart';
import 'features/residente/domain/usecases/obtener_mi_informacion_usecase.dart';
import 'features/residente/presentation/bloc/residente_mi_informacion_bloc.dart';
import 'features/paqueteria/data/datasources/historial_paqueteria_remote_data_source.dart';
import 'features/paqueteria/data/datasources/paqueteria_remote_data_source.dart';
import 'features/paqueteria/data/repositories/historial_paqueteria_repository_impl.dart';
import 'features/paqueteria/data/repositories/paqueteria_repository_impl.dart';
import 'features/paqueteria/domain/usecases/actualizar_paquete_usecase.dart';
import 'features/paqueteria/domain/usecases/descargar_historial_paqueteria_usecase.dart';
import 'features/paqueteria/domain/usecases/listar_historial_paqueteria_usecase.dart';
import 'features/paqueteria/domain/usecases/recuperar_historial_paqueteria_usecase.dart';
import 'features/paqueteria/domain/usecases/vista_previa_historial_paqueteria_usecase.dart';
import 'features/paqueteria/domain/usecases/listar_paquetes_usecase.dart';
import 'features/paqueteria/domain/usecases/listar_unidades_usecase.dart';
import 'features/paqueteria/domain/usecases/marcar_paquete_retirado_usecase.dart';
import 'features/paqueteria/domain/usecases/registrar_paquete_usecase.dart';
import 'features/paqueteria/presentation/bloc/historial_paqueteria_bloc.dart';
import 'features/reservas/data/datasources/historial_quincho_remote_data_source.dart';
import 'features/reservas/data/repositories/historial_quincho_repository_impl.dart';
import 'features/reservas/domain/usecases/descargar_historial_quincho_usecase.dart';
import 'features/reservas/domain/usecases/listar_historial_quincho_usecase.dart';
import 'features/reservas/domain/usecases/recuperar_historial_quincho_usecase.dart';
import 'features/reservas/domain/usecases/vista_previa_historial_quincho_usecase.dart';
import 'features/reservas/presentation/bloc/historial_quincho_bloc.dart';
import 'features/cambio_unidad_residente/data/datasources/historial_cambio_unidad_remote_data_source.dart';
import 'features/cambio_unidad_residente/data/repositories/historial_cambio_unidad_repository_impl.dart';
import 'features/cambio_unidad_residente/domain/usecases/descargar_historial_cambio_unidad_usecase.dart';
import 'features/cambio_unidad_residente/domain/usecases/listar_historial_pdf_cambio_unidad_usecase.dart';
import 'features/cambio_unidad_residente/domain/usecases/recuperar_historial_cambio_unidad_usecase.dart';
import 'features/cambio_unidad_residente/domain/usecases/vista_previa_historial_cambio_unidad_usecase.dart';
import 'features/cambio_unidad_residente/presentation/bloc/historial_cambio_unidad_bloc.dart';
import 'features/solicitudes_residente/data/datasources/historial_pdf_solicitudes_remote_data_source.dart';
import 'features/solicitudes_residente/data/repositories/historial_pdf_solicitudes_repository_impl.dart';
import 'features/solicitudes_residente/domain/usecases/descargar_historial_pdf_solicitudes_usecase.dart';
import 'features/solicitudes_residente/domain/usecases/listar_historial_pdf_solicitudes_usecase.dart';
import 'features/solicitudes_residente/domain/usecases/recuperar_historial_pdf_solicitudes_usecase.dart';
import 'features/solicitudes_residente/domain/usecases/vista_previa_historial_pdf_solicitudes_usecase.dart';
import 'features/solicitudes_residente/presentation/bloc/historial_pdf_solicitudes_bloc.dart';
import 'features/paqueteria/presentation/bloc/paqueteria_bloc.dart';
import 'features/solicitar_unidad/data/datasources/solicitar_unidad_remote_data_source.dart';
import 'features/solicitar_unidad/data/repositories/solicitar_unidad_repository_impl.dart';
import 'features/solicitar_unidad/domain/usecases/enviar_solicitud_unidad_usecase.dart';
import 'features/solicitar_unidad/domain/usecases/listar_proyectos_solicitud_unidad_usecase.dart';
import 'features/solicitar_unidad/domain/usecases/listar_unidades_disponibles_usecase.dart';
import 'features/solicitar_unidad/presentation/bloc/solicitar_unidad_bloc.dart';
import 'features/solicitudes_residente/data/datasources/solicitudes_residente_remote_data_source.dart';
import 'features/solicitudes_residente/data/repositories/solicitudes_residente_repository_impl.dart';
import 'features/solicitudes_residente/domain/usecases/aprobar_solicitud_usecase.dart';
import 'features/solicitudes_residente/domain/usecases/listar_historial_usecase.dart';
import 'features/solicitudes_residente/domain/usecases/listar_mis_solicitudes_usecase.dart';
import 'features/solicitudes_residente/domain/usecases/listar_pendientes_usecase.dart';
import 'features/solicitudes_residente/domain/usecases/rechazar_solicitud_usecase.dart';
import 'features/solicitudes_residente/presentation/bloc/mi_solicitud_residente_bloc.dart';
import 'features/solicitudes_residente/presentation/bloc/solicitudes_residente_bloc.dart';
import 'features/superadmin/presentation/bloc/superadmin_bloc.dart';
import 'features/empleados/data/datasources/empleados_remote_data_source.dart';
import 'features/empleados/data/repositories/empleados_repository_impl.dart';
import 'features/empleados/domain/usecases/actualizar_sueldo_empleado_usecase.dart';
import 'features/empleados/domain/usecases/crear_empleado_usecase.dart';
import 'features/empleados/domain/usecases/eliminar_empleado_usecase.dart';
import 'features/empleados/domain/usecases/listar_empleados_usecase.dart';
import 'features/empleados/domain/usecases/listar_historial_empleados_usecase.dart';
import 'features/empleados/presentation/bloc/empleados_bloc.dart';
import 'features/servicios/data/datasources/servicios_remote_data_source.dart';
import 'features/servicios/data/repositories/servicios_repository_impl.dart';
import 'features/servicios/domain/usecases/actualizar_trabajador_usecase.dart';
import 'features/servicios/domain/usecases/crear_trabajador_usecase.dart';
import 'features/servicios/domain/usecases/eliminar_trabajador_usecase.dart';
import 'features/servicios/domain/usecases/listar_trabajadores_usecase.dart';
import 'features/servicios/presentation/bloc/servicios_bloc.dart';
import 'features/registro_residente/data/datasources/registro_residente_remote_data_source.dart';
import 'features/registro_residente/data/repositories/registro_residente_repository_impl.dart';
import 'features/registro_residente/domain/usecases/listar_proyectos_registro_usecase.dart';
import 'features/registro_residente/domain/usecases/listar_unidades_registro_usecase.dart';
import 'features/registro_residente/domain/usecases/registrar_solicitud_residente_usecase.dart';
import 'features/registro_residente/presentation/bloc/registro_residente_bloc.dart';
import 'features/marketplace/data/datasources/marketplace_remote_data_source.dart';
import 'features/marketplace/data/repositories/marketplace_repository_impl.dart';
import 'features/marketplace/domain/usecases/actualizar_publicacion_usecase.dart';
import 'features/marketplace/domain/usecases/alternar_favorito_usecase.dart';
import 'features/marketplace/domain/usecases/aprobar_solicitud_usecase.dart';
import 'features/marketplace/domain/usecases/crear_publicacion_usecase.dart';
import 'features/marketplace/domain/usecases/eliminar_publicacion_usecase.dart';
import 'features/marketplace/domain/usecases/listar_favoritos_marketplace_usecase.dart';
import 'features/marketplace/domain/usecases/listar_historial_marketplace_usecase.dart';
import 'features/marketplace/domain/usecases/listar_operaciones_marketplace_usecase.dart';
import 'features/marketplace/domain/usecases/listar_mis_publicaciones_usecase.dart';
import 'features/marketplace/domain/usecases/listar_publicaciones_usecase.dart';
import 'features/marketplace/domain/usecases/listar_solicitudes_usecase.dart';
import 'features/marketplace/domain/usecases/marcar_publicacion_vendida_usecase.dart';
import 'features/marketplace/domain/usecases/rechazar_solicitud_usecase.dart';
import 'features/marketplace/domain/usecases/retirar_publicacion_usecase.dart';
import 'features/marketplace/presentation/bloc/marketplace_bloc.dart';
import 'features/reservas/data/datasources/reservas_remote_data_source.dart';
import 'features/reservas/data/repositories/reservas_repository_impl.dart';
import 'features/reservas/domain/usecases/actualizar_precio_referencia_usecase.dart';
import 'features/reservas/domain/usecases/aprobar_reserva_usecase.dart';
import 'features/reservas/domain/usecases/bloquear_dia_reserva_usecase.dart';
import 'features/reservas/domain/usecases/cancelar_reserva_usecase.dart';
import 'features/reservas/domain/usecases/crear_reserva_usecase.dart';
import 'features/reservas/domain/usecases/desbloquear_dia_reserva_usecase.dart';
import 'features/reservas/domain/usecases/iniciar_pago_reserva_usecase.dart';
import 'features/reservas/domain/usecases/listar_bloqueos_reserva_usecase.dart';
import 'features/reservas/domain/usecases/listar_espacios_reservables_usecase.dart';
import 'features/reservas/domain/usecases/listar_mis_reservas_usecase.dart';
import 'features/reservas/domain/usecases/listar_reservas_gestion_usecase.dart';
import 'features/reservas/domain/usecases/listar_unidades_reservables_usecase.dart';
import 'features/reservas/domain/usecases/obtener_calendario_espacio_usecase.dart';
import 'features/reservas/domain/usecases/obtener_terminos_reserva_usecase.dart';
import 'features/reservas/domain/usecases/rechazar_reserva_usecase.dart';
import 'features/reservas/presentation/bloc/reservas_bloc.dart';
import 'features/control_acceso/data/datasources/control_acceso_remote_data_source.dart';
import 'features/control_acceso/data/repositories/control_acceso_repository_impl.dart';
import 'features/control_acceso/domain/usecases/actualizar_configuracion_usecase.dart';
import 'features/control_acceso/domain/usecases/cancelar_visita_usecase.dart';
import 'features/control_acceso/domain/usecases/crear_visita_usecase.dart';
import 'features/control_acceso/domain/usecases/listar_bitacora_usecase.dart';
import 'features/control_acceso/domain/usecases/listar_estacionamientos_usecase.dart';
import 'features/control_acceso/domain/usecases/listar_mis_unidades_usecase.dart';
import 'features/control_acceso/domain/usecases/listar_mis_visitas_usecase.dart';
import 'features/control_acceso/domain/usecases/listar_unidades_control_acceso_usecase.dart';
import 'features/control_acceso/domain/usecases/listar_visitas_esperadas_usecase.dart';
import 'features/control_acceso/domain/usecases/obtener_configuracion_usecase.dart';
import 'features/control_acceso/domain/usecases/registrar_acceso_usecase.dart';
import 'features/control_acceso/domain/usecases/registrar_salida_usecase.dart';
import 'features/conserjes/data/datasources/conserjes_remote_data_source.dart';
import 'features/conserjes/data/repositories/conserjes_repository_impl.dart';
import 'features/conserjes/domain/usecases/cambiar_estado_conserje_usecase.dart';
import 'features/conserjes/domain/usecases/crear_conserje_usecase.dart';
import 'features/conserjes/domain/usecases/listar_conserjes_usecase.dart';
import 'features/conserjes/domain/usecases/vincular_conserje_usecase.dart';
import 'features/conserjes/presentation/bloc/conserjes_bloc.dart';
import 'features/control_acceso/presentation/bloc/control_acceso_bloc.dart';
import 'features/alertas_noticias/data/datasources/comunicados_remote_data_source.dart';
import 'features/alertas_noticias/data/repositories/comunicados_repository_impl.dart';
import 'features/alertas_noticias/domain/usecases/crear_comunicado_usecase.dart';
import 'features/alertas_noticias/domain/usecases/eliminar_comunicado_usecase.dart';
import 'features/alertas_noticias/domain/usecases/listar_alertas_comunicados_usecase.dart';
import 'features/alertas_noticias/domain/usecases/listar_historial_comunicados_usecase.dart';
import 'features/alertas_noticias/domain/usecases/listar_noticias_comunicados_usecase.dart';
import 'features/alertas_noticias/domain/usecases/resolver_comunicado_usecase.dart';
import 'features/alertas_noticias/presentation/bloc/comunicados_bloc.dart';
import 'features/notificaciones/data/datasources/notificaciones_remote_data_source.dart';
import 'features/notificaciones/data/repositories/notificaciones_repository_impl.dart';
import 'features/notificaciones/domain/usecases/contar_notificaciones_no_leidas_usecase.dart';
import 'features/notificaciones/domain/usecases/listar_notificaciones_usecase.dart';
import 'features/notificaciones/domain/usecases/marcar_notificacion_leida_usecase.dart';
import 'features/notificaciones/domain/usecases/marcar_todas_notificaciones_leidas_usecase.dart';
import 'features/notificaciones/presentation/bloc/notificaciones_bloc.dart';
import 'features/tenant/presentation/bloc/tenant_bloc.dart';
import 'features/votaciones/data/datasources/votaciones_remote_data_source.dart';
import 'features/votaciones/data/repositories/votaciones_repository_impl.dart';
import 'features/votaciones/domain/usecases/crear_votacion_usecase.dart';
import 'features/votaciones/domain/usecases/emitir_voto_usecase.dart';
import 'features/votaciones/domain/usecases/listar_votaciones_usecase.dart';
import 'features/votaciones/presentation/bloc/votaciones_bloc.dart';

void main() {
  runApp(const TorreManagerApp());
}

class TorreManagerApp extends StatefulWidget {
  const TorreManagerApp({super.key});

  @override
  State<TorreManagerApp> createState() => _TorreManagerAppState();
}

class _TorreManagerAppState extends State<TorreManagerApp> {
  late final AuthBloc _authBloc;
  late final InfraestructuraBloc _infraestructuraBloc;
  late final SuperadminBloc _superadminBloc;
  late final ProyectoWizardBloc _proyectoWizardBloc;
  late final AdministradoresBloc _administradoresBloc;
  late final TenantBloc _tenantBloc;
  late final ModulosDashboardBloc _modulosDashboardBloc;
  late final ConfiguracionGastoComunBloc _configuracionGastoComunBloc;
  late final BoletasGastoComunBloc _boletasGastoComunBloc;
  late final MetricasGastoComunBloc _metricasGastoComunBloc;
  late final PagosGastoComunAdminBloc _pagosGastoComunAdminBloc;
  late final MultasGastoComunBloc _multasGastoComunBloc;
  late final ReportesDiariosBloc _reportesDiariosBloc;
  late final HistorialGastoComunUnidadBloc _historialGastoComunUnidadBloc;
  late final FuncionesDashboardBloc _funcionesDashboardBloc;
  late final MetricasDashboardBloc _metricasDashboardBloc;
  late final ResumenResidenteBloc _resumenResidenteBloc;
  late final ResidenteMiInformacionBloc _residenteMiInformacionBloc;
  late final AsistenteAdminBloc _asistenteAdminBloc;
  late final AsistenteBloc _asistenteBloc;
  late final PaqueteriaBloc _paqueteriaBloc;
  late final HistorialPaqueteriaBloc _historialPaqueteriaBloc;
  late final HistorialQuinchoBloc _historialQuinchoBloc;
  late final HistorialCambioUnidadBloc _historialCambioUnidadBloc;
  late final HistorialPdfSolicitudesBloc _historialPdfSolicitudesBloc;
  late final SolicitudesResidenteBloc _solicitudesResidenteBloc;
  late final MiSolicitudResidenteBloc _miSolicitudResidenteBloc;
  late final ServiciosBloc _serviciosBloc;
  late final EmpleadosBloc _empleadosBloc;
  late final ConserjesBloc _conserjesBloc;
  late final MarketplaceBloc _marketplaceBloc;
  late final ReservasBloc _reservasBloc;
  late final ControlAccesoBloc _controlAccesoBloc;
  late final CambioUnidadResidenteBloc _cambioUnidadResidenteBloc;
  late final ComunicadosBloc _comunicadosBloc;
  late final RegistroResidenteBloc _registroResidenteBloc;
  late final SolicitarUnidadBloc _solicitarUnidadBloc;
  late final NotificacionesBloc _notificacionesBloc;
  late final VotacionesBloc _votacionesBloc;
  late final GoRouter _router;

  String? _ultimoProyectoId;
  int _generacionesGastoComunVistas = 0;
  late final ThemeModeController _themeModeController;

  @override
  void initState() {
    super.initState();

    ErrorWidget.builder = (details) => const AppErrorView();
    unawaited(AppTypography.preload());

    _themeModeController = ThemeModeController();
    unawaited(_themeModeController.load());

    final tokenStorage = SecureTokenStorage();
    final proyectoActivoStore = SharedPreferencesProyectoActivoStore();
    final dioClient = DioClient(tokenStorage, proyectoActivoStore);
    final apiClient = ApiClient(dioClient.dio);

    final authDataSource = AuthRemoteDataSource(apiClient);
    final authRepository = AuthRepositoryImpl(authDataSource, tokenStorage);
    final loginUseCase = LoginUseCase(authRepository);

    _authBloc = AuthBloc(loginUseCase, authRepository);
    dioClient.onUnauthorized = () => _authBloc.add(const SesionExpirada());
    _authBloc.add(const AuthCheckRequested());

    final infraestructuraDataSource = InfraestructuraRemoteDataSource(
      apiClient,
    );
    final infraestructuraRepository = InfraestructuraRepositoryImpl(
      infraestructuraDataSource,
    );

    _infraestructuraBloc = InfraestructuraBloc(
      obtenerArbolUseCase: ObtenerArbolInfraestructuraUseCase(
        infraestructuraRepository,
      ),
      registrarAgrupacionUseCase: RegistrarAgrupacionEnCascadaUseCase(
        infraestructuraRepository,
      ),
      crearUnidadAccesoriaUseCase: CrearUnidadAccesoriaUseCase(
        infraestructuraRepository,
      ),
      asignarUnidadAccesoriaUseCase: AsignarUnidadAccesoriaUseCase(
        infraestructuraRepository,
      ),
      obtenerProyectoUseCase: ObtenerProyectoDelUsuarioUseCase(
        infraestructuraRepository,
      ),
    );

    final superadminDataSource = SuperadminRemoteDataSource(apiClient);
    final superadminRepository = SuperadminRepositoryImpl(superadminDataSource);

    _superadminBloc = SuperadminBloc(
      listarProyectosUseCase: ListarProyectosUseCase(superadminRepository),
      crearProyectoUseCase: CrearProyectoUseCase(superadminRepository),
      obtenerProyectoUseCase: ObtenerProyectoUseCase(superadminRepository),
      actualizarProyectoUseCase: ActualizarProyectoUseCase(
        superadminRepository,
      ),
      eliminarProyectoUseCase: EliminarProyectoUseCase(superadminRepository),
      obtenerEstructuraUseCase: ObtenerArbolInfraestructuraUseCase(
        infraestructuraRepository,
      ),
      crearUnidadesAccesoriasEnLoteUseCase:
          CrearUnidadesAccesoriasEnLoteUseCase(infraestructuraRepository),
      asignarUnidadAccesoriaUseCase: AsignarUnidadAccesoriaUseCase(
        infraestructuraRepository,
      ),
    );

    _administradoresBloc = AdministradoresBloc(
      listarAdministradoresUseCase: ListarAdministradoresUseCase(
        superadminRepository,
      ),
      crearAdministradorUseCase: CrearAdministradorUseCase(
        superadminRepository,
      ),
    );

    _proyectoWizardBloc = ProyectoWizardBloc(
      iniciarProyectoBorradorUseCase: IniciarProyectoBorradorUseCase(
        superadminRepository,
      ),
      guardarPasoProyectoUseCase: GuardarPasoProyectoUseCase(
        superadminRepository,
      ),
      descartarProyectoBorradorUseCase: DescartarProyectoBorradorUseCase(
        superadminRepository,
      ),
    );

    _tenantBloc = TenantBloc(
      listarMisProyectosUseCase: ListarMisProyectosUseCase(
        superadminRepository,
      ),
      proyectoActivoStore: proyectoActivoStore,
    );

    final dashboardDataSource = DashboardRemoteDataSource(apiClient);
    final dashboardRepository = DashboardRepositoryImpl(dashboardDataSource);
    _modulosDashboardBloc = ModulosDashboardBloc(
      obtenerModulosUseCase: ObtenerModulosDashboardUseCase(
        dashboardRepository,
      ),
    );

    final gastosComunesDataSource = GastosComunesRemoteDataSource(apiClient);
    final gastosComunesRepository = GastosComunesRepositoryImpl(
      gastosComunesDataSource,
    );
    _configuracionGastoComunBloc = ConfiguracionGastoComunBloc(
      obtenerConfiguracion: ObtenerConfiguracionGastoComunUseCase(
        gastosComunesRepository,
      ),
      guardarConfiguracion: GuardarConfiguracionGastoComunUseCase(
        gastosComunesRepository,
      ),
      obtenerPeriodo: ObtenerPeriodoGastoComunUseCase(gastosComunesRepository),
      guardarPeriodo: GuardarPeriodoGastoComunUseCase(gastosComunesRepository),
      generarBoletas: GenerarBoletasGastoComunUseCase(gastosComunesRepository),
      listarHistorial: ListarHistorialGastoComunUseCase(
        gastosComunesRepository,
      ),
    );
    _boletasGastoComunBloc = BoletasGastoComunBloc(
      obtenerEstadoCuenta: ObtenerEstadoCuentaGastoComunUseCase(
        gastosComunesRepository,
      ),
      iniciarPago: IniciarPagoGastoComunUseCase(gastosComunesRepository),
    );
    _metricasGastoComunBloc = MetricasGastoComunBloc(
      obtenerMetricas: ObtenerMetricasGastoComunUseCase(
        gastosComunesRepository,
      ),
    );
    _pagosGastoComunAdminBloc = PagosGastoComunAdminBloc(
      listarPagos: ListarPagosGastoComunUseCase(gastosComunesRepository),
    );
    _multasGastoComunBloc = MultasGastoComunBloc(
      listarMultas: ListarMultasGastoComunUseCase(gastosComunesRepository),
      listarHistorial: ListarHistorialMultasGastoComunUseCase(
        gastosComunesRepository,
      ),
      listarUnidades: ListarUnidadesMultaUseCase(gastosComunesRepository),
      crearMulta: CrearMultaGastoComunUseCase(gastosComunesRepository),
      eliminarMulta: EliminarMultaGastoComunUseCase(gastosComunesRepository),
    );

    final reportesDataSource = ReportesRemoteDataSource(apiClient);
    final reportesRepository = ReportesRepositoryImpl(reportesDataSource);
    _reportesDiariosBloc = ReportesDiariosBloc(
      listar: ListarReportesDiariosUseCase(reportesRepository),
      generar: GenerarReporteDiarioUseCase(reportesRepository),
      descargar: DescargarReporteDiarioUseCase(reportesRepository),
      previsualizar: PrevisualizarReporteDiarioUseCase(reportesRepository),
      exportarPagos: ExportarPagosGastoComunUseCase(reportesRepository),
      listarGuardados: ListarReportesPagosGuardadosUseCase(reportesRepository),
      descargarGuardado: DescargarReportePagosGuardadoUseCase(
        reportesRepository,
      ),
    );
    _historialGastoComunUnidadBloc = HistorialGastoComunUnidadBloc(
      listarUnidades: ListarUnidadesReporteUseCase(reportesRepository),
      generar: GenerarHistorialGastoComunUnidadUseCase(reportesRepository),
    );

    final residenteDataSource = ResidenteRemoteDataSource(apiClient);
    final residenteRepository = ResidenteRepositoryImpl(residenteDataSource);
    _residenteMiInformacionBloc = ResidenteMiInformacionBloc(
      obtenerMiInformacionUseCase: ObtenerMiInformacionUseCase(
        residenteRepository,
      ),
    );

    final asistenteAdminDataSource = AsistenteAdminRemoteDataSource(apiClient);
    final asistenteAdminRepository = AsistenteAdminRepositoryImpl(
      asistenteAdminDataSource,
    );
    _asistenteAdminBloc = AsistenteAdminBloc(
      obtenerDocumentoUseCase: ObtenerDocumentoUseCase(
        asistenteAdminRepository,
      ),
      subirDocumentoUseCase: SubirDocumentoUseCase(asistenteAdminRepository),
      eliminarDocumentoUseCase: EliminarDocumentoUseCase(
        asistenteAdminRepository,
      ),
    );

    final asistenteDataSource = AsistenteRemoteDataSource(apiClient);
    final asistenteRepository = AsistenteRepositoryImpl(asistenteDataSource);
    _asistenteBloc = AsistenteBloc(
      consultarUseCase: ConsultarAsistenteUseCase(asistenteRepository),
    );

    final paqueteriaDataSource = PaqueteriaRemoteDataSource(apiClient);
    final paqueteriaRepository = PaqueteriaRepositoryImpl(paqueteriaDataSource);
    _paqueteriaBloc = PaqueteriaBloc(
      listarUseCase: ListarPaquetesUseCase(paqueteriaRepository),
      registrarUseCase: RegistrarPaqueteUseCase(paqueteriaRepository),
      marcarRetiradoUseCase: MarcarPaqueteRetiradoUseCase(paqueteriaRepository),
      actualizarUseCase: ActualizarPaqueteUseCase(paqueteriaRepository),
      listarUnidadesUseCase: ListarUnidadesUseCase(paqueteriaRepository),
    );
    final historialPdfSolicitudesRepository =
        HistorialPdfSolicitudesRepositoryImpl(
          HistorialPdfSolicitudesRemoteDataSource(apiClient),
        );
    _historialPdfSolicitudesBloc = HistorialPdfSolicitudesBloc(
      listar: ListarHistorialPdfSolicitudesUseCase(
        historialPdfSolicitudesRepository,
      ),
      recuperar: RecuperarHistorialPdfSolicitudesUseCase(
        historialPdfSolicitudesRepository,
      ),
      descargar: DescargarHistorialPdfSolicitudesUseCase(
        historialPdfSolicitudesRepository,
      ),
      vistaPrevia: VistaPreviaHistorialPdfSolicitudesUseCase(
        historialPdfSolicitudesRepository,
      ),
    );
    final historialCambioUnidadRepository = HistorialCambioUnidadRepositoryImpl(
      HistorialCambioUnidadRemoteDataSource(apiClient),
    );
    _historialCambioUnidadBloc = HistorialCambioUnidadBloc(
      listar: ListarHistorialPdfCambioUnidadUseCase(
        historialCambioUnidadRepository,
      ),
      recuperar: RecuperarHistorialCambioUnidadUseCase(
        historialCambioUnidadRepository,
      ),
      descargar: DescargarHistorialCambioUnidadUseCase(
        historialCambioUnidadRepository,
      ),
      vistaPrevia: VistaPreviaHistorialCambioUnidadUseCase(
        historialCambioUnidadRepository,
      ),
    );
    final historialQuinchoRepository = HistorialQuinchoRepositoryImpl(
      HistorialQuinchoRemoteDataSource(apiClient),
    );
    _historialQuinchoBloc = HistorialQuinchoBloc(
      listar: ListarHistorialQuinchoUseCase(historialQuinchoRepository),
      recuperar: RecuperarHistorialQuinchoUseCase(historialQuinchoRepository),
      descargar: DescargarHistorialQuinchoUseCase(historialQuinchoRepository),
      vistaPrevia: VistaPreviaHistorialQuinchoUseCase(
        historialQuinchoRepository,
      ),
    );
    final historialPaqueteriaRepository = HistorialPaqueteriaRepositoryImpl(
      HistorialPaqueteriaRemoteDataSource(apiClient),
    );
    _historialPaqueteriaBloc = HistorialPaqueteriaBloc(
      listar: ListarHistorialPaqueteriaUseCase(historialPaqueteriaRepository),
      recuperar: RecuperarHistorialPaqueteriaUseCase(
        historialPaqueteriaRepository,
      ),
      descargar: DescargarHistorialPaqueteriaUseCase(
        historialPaqueteriaRepository,
      ),
      vistaPrevia: VistaPreviaHistorialPaqueteriaUseCase(
        historialPaqueteriaRepository,
      ),
    );

    final solicitudesResidenteDataSource = SolicitudesResidenteRemoteDataSource(
      apiClient,
    );
    final solicitudesResidenteRepository = SolicitudesResidenteRepositoryImpl(
      solicitudesResidenteDataSource,
    );
    _solicitudesResidenteBloc = SolicitudesResidenteBloc(
      ListarSolicitudesPendientesUseCase(solicitudesResidenteRepository),
      ListarHistorialSolicitudesUseCase(solicitudesResidenteRepository),
      AprobarSolicitudUseCase(solicitudesResidenteRepository),
      RechazarSolicitudUseCase(solicitudesResidenteRepository),
    );
    _miSolicitudResidenteBloc = MiSolicitudResidenteBloc(
      ListarMisSolicitudesUseCase(solicitudesResidenteRepository),
    );

    final registroResidenteDataSource = RegistroResidenteRemoteDataSource(
      apiClient,
    );
    final registroResidenteRepository = RegistroResidenteRepositoryImpl(
      registroResidenteDataSource,
    );
    _registroResidenteBloc = RegistroResidenteBloc(
      listarProyectosUseCase: ListarProyectosRegistroUseCase(
        registroResidenteRepository,
      ),
      listarUnidadesUseCase: ListarUnidadesRegistroUseCase(
        registroResidenteRepository,
      ),
      registrarUseCase: RegistrarSolicitudResidenteUseCase(
        registroResidenteRepository,
      ),
    );

    final solicitarUnidadRepository = SolicitarUnidadRepositoryImpl(
      SolicitarUnidadRemoteDataSource(apiClient),
    );
    _solicitarUnidadBloc = SolicitarUnidadBloc(
      listarProyectosUseCase: ListarProyectosSolicitudUnidadUseCase(
        solicitarUnidadRepository,
      ),
      listarUnidadesUseCase: ListarUnidadesDisponiblesUseCase(
        solicitarUnidadRepository,
      ),
      enviarUseCase: EnviarSolicitudUnidadUseCase(solicitarUnidadRepository),
    );

    final funcionesDashboardDataSource = FuncionesDashboardRemoteDataSource(
      apiClient,
    );
    final funcionesDashboardRepository = FuncionesDashboardRepositoryImpl(
      funcionesDashboardDataSource,
    );
    _funcionesDashboardBloc = FuncionesDashboardBloc(
      obtenerFunciones: ObtenerFuncionesDashboardUseCase(
        funcionesDashboardRepository,
      ),
    );

    final metricasDashboardDataSource = MetricasDashboardRemoteDataSource(
      apiClient,
    );
    final metricasDashboardRepository = MetricasDashboardRepositoryImpl(
      metricasDashboardDataSource,
    );
    _metricasDashboardBloc = MetricasDashboardBloc(
      obtenerMetricas: ObtenerMetricasDashboardUseCase(
        metricasDashboardRepository,
      ),
    );
    _resumenResidenteBloc = ResumenResidenteBloc(
      obtenerResumen: ObtenerResumenDashboardResidenteUseCase(
        metricasDashboardRepository,
      ),
    );

    final serviciosDataSource = ServiciosRemoteDataSource(apiClient);
    final serviciosRepository = ServiciosRepositoryImpl(serviciosDataSource);
    _serviciosBloc = ServiciosBloc(
      listar: ListarTrabajadoresUseCase(serviciosRepository),
      crear: CrearTrabajadorUseCase(serviciosRepository),
      actualizar: ActualizarTrabajadorUseCase(serviciosRepository),
      eliminar: EliminarTrabajadorUseCase(serviciosRepository),
    );

    final empleadosDataSource = EmpleadosRemoteDataSource(apiClient);
    final empleadosRepository = EmpleadosRepositoryImpl(empleadosDataSource);
    _empleadosBloc = EmpleadosBloc(
      listar: ListarEmpleadosUseCase(empleadosRepository),
      crear: CrearEmpleadoUseCase(empleadosRepository),
      actualizarSueldo: ActualizarSueldoEmpleadoUseCase(empleadosRepository),
      eliminar: EliminarEmpleadoUseCase(empleadosRepository),
      listarHistorial: ListarHistorialEmpleadosUseCase(empleadosRepository),
    );

    final conserjesDataSource = ConserjesRemoteDataSource(apiClient);
    final conserjesRepository = ConserjesRepositoryImpl(conserjesDataSource);
    _conserjesBloc = ConserjesBloc(
      listarConserjes: ListarConserjesUseCase(conserjesRepository),
      crearConserje: CrearConserjeUseCase(conserjesRepository),
      vincularConserje: VincularConserjeUseCase(conserjesRepository),
      cambiarEstadoConserje: CambiarEstadoConserjeUseCase(conserjesRepository),
    );

    final marketplaceDataSource = MarketplaceRemoteDataSource(apiClient);
    final marketplaceRepository = MarketplaceRepositoryImpl(
      marketplaceDataSource,
    );
    _marketplaceBloc = MarketplaceBloc(
      listar: ListarPublicacionesUseCase(marketplaceRepository),
      listarMias: ListarMisPublicacionesUseCase(marketplaceRepository),
      listarFavoritos: ListarFavoritosMarketplaceUseCase(marketplaceRepository),
      listarHistorial: ListarHistorialMarketplaceUseCase(marketplaceRepository),
      listarOperaciones: ListarOperacionesMarketplaceUseCase(
        marketplaceRepository,
      ),
      crear: CrearPublicacionUseCase(marketplaceRepository),
      actualizar: ActualizarPublicacionUseCase(marketplaceRepository),
      retirar: RetirarPublicacionUseCase(marketplaceRepository),
      vender: MarcarPublicacionVendidaUseCase(marketplaceRepository),
      eliminar: EliminarPublicacionUseCase(marketplaceRepository),
      favorito: AlternarFavoritoUseCase(marketplaceRepository),
      listarSolicitudes: ListarSolicitudesUseCase(marketplaceRepository),
      aprobarSolicitud: AprobarSolicitudMarketplaceUseCase(
        marketplaceRepository,
      ),
      rechazarSolicitud: RechazarSolicitudMarketplaceUseCase(
        marketplaceRepository,
      ),
    );

    final reservasDataSource = ReservasRemoteDataSource(apiClient);
    final reservasRepository = ReservasRepositoryImpl(reservasDataSource);
    _reservasBloc = ReservasBloc(
      listarEspacios: ListarEspaciosReservablesUseCase(reservasRepository),
      obtenerCalendario: ObtenerCalendarioEspacioUseCase(reservasRepository),
      listarUnidades: ListarUnidadesReservablesUseCase(reservasRepository),
      obtenerTerminos: ObtenerTerminosReservaUseCase(reservasRepository),
      listarMisReservas: ListarMisReservasUseCase(reservasRepository),
      listarGestion: ListarReservasGestionUseCase(reservasRepository),
      crear: CrearReservaUseCase(reservasRepository),
      aprobar: AprobarReservaUseCase(reservasRepository),
      rechazar: RechazarReservaUseCase(reservasRepository),
      cancelar: CancelarReservaUseCase(reservasRepository),
      actualizarPrecio: ActualizarPrecioReferenciaUseCase(reservasRepository),
      iniciarPago: IniciarPagoReservaUseCase(reservasRepository),
      listarBloqueos: ListarBloqueosReservaUseCase(reservasRepository),
      bloquearDia: BloquearDiaReservaUseCase(reservasRepository),
      desbloquearDia: DesbloquearDiaReservaUseCase(reservasRepository),
    );

    final votacionesDataSource = VotacionesRemoteDataSource(apiClient);
    final votacionesRepository = VotacionesRepositoryImpl(votacionesDataSource);
    _votacionesBloc = VotacionesBloc(
      listar: ListarVotacionesUseCase(votacionesRepository),
      crear: CrearVotacionUseCase(votacionesRepository),
      votar: EmitirVotoUseCase(votacionesRepository),
    );

    final controlAccesoDataSource = ControlAccesoRemoteDataSource(apiClient);
    final controlAccesoRepository = ControlAccesoRepositoryImpl(
      controlAccesoDataSource,
    );
    _controlAccesoBloc = ControlAccesoBloc(
      listarMisVisitas: ListarMisVisitasUseCase(controlAccesoRepository),
      crearVisita: CrearVisitaUseCase(controlAccesoRepository),
      cancelarVisita: CancelarVisitaUseCase(controlAccesoRepository),
      listarMisUnidades: ListarMisUnidadesUseCase(controlAccesoRepository),
      listarVisitasEsperadas: ListarVisitasEsperadasUseCase(
        controlAccesoRepository,
      ),
      listarUnidades: ListarUnidadesControlAccesoUseCase(
        controlAccesoRepository,
      ),
      listarBitacora: ListarBitacoraUseCase(controlAccesoRepository),
      listarEstacionamientos: ListarEstacionamientosUseCase(
        controlAccesoRepository,
      ),
      registrarAcceso: RegistrarAccesoUseCase(controlAccesoRepository),
      registrarSalida: RegistrarSalidaUseCase(controlAccesoRepository),
      obtenerConfiguracion: ObtenerConfiguracionUseCase(
        controlAccesoRepository,
      ),
      actualizarConfiguracion: ActualizarConfiguracionUseCase(
        controlAccesoRepository,
      ),
    );

    final cambioUnidadDataSource = CambioUnidadResidenteRemoteDataSource(
      apiClient,
    );
    final cambioUnidadRepository = CambioUnidadResidenteRepositoryImpl(
      cambioUnidadDataSource,
    );
    _cambioUnidadResidenteBloc = CambioUnidadResidenteBloc(
      listarOcupantes: ListarOcupantesUseCase(cambioUnidadRepository),
      listarUnidades: ListarUnidadesCambioUnidadUseCase(cambioUnidadRepository),
      listarHistorial: ListarHistorialCambioUnidadUseCase(
        cambioUnidadRepository,
      ),
      listarResidentes: ListarResidentesSinUnidadUseCase(
        cambioUnidadRepository,
      ),
      mover: MoverResidenteUseCase(cambioUnidadRepository),
      liberar: LiberarUnidadUseCase(cambioUnidadRepository),
      anexar: AnexarResidenteUseCase(cambioUnidadRepository),
    );

    final comunicadosDataSource = ComunicadosRemoteDataSource(apiClient);
    final comunicadosRepository = ComunicadosRepositoryImpl(
      comunicadosDataSource,
    );
    _comunicadosBloc = ComunicadosBloc(
      listarAlertas: ListarAlertasComunicadosUseCase(comunicadosRepository),
      listarNoticias: ListarNoticiasComunicadosUseCase(comunicadosRepository),
      listarHistorial: ListarHistorialComunicadosUseCase(comunicadosRepository),
      crear: CrearComunicadoUseCase(comunicadosRepository),
      resolver: ResolverComunicadoUseCase(comunicadosRepository),
      eliminar: EliminarComunicadoUseCase(comunicadosRepository),
    );

    final notificacionesDataSource = NotificacionesRemoteDataSource(apiClient);
    final notificacionesRepository = NotificacionesRepositoryImpl(
      notificacionesDataSource,
    );
    _notificacionesBloc = NotificacionesBloc(
      listar: ListarNotificacionesUseCase(notificacionesRepository),
      contarNoLeidas: ContarNotificacionesNoLeidasUseCase(
        notificacionesRepository,
      ),
      marcarLeida: MarcarNotificacionLeidaUseCase(notificacionesRepository),
      marcarTodas: MarcarTodasNotificacionesLeidasUseCase(
        notificacionesRepository,
      ),
    );

    _authBloc.stream.listen((state) {
      if (state is AuthSuccess || state is AuthUnauthenticated) {
        _paqueteriaBloc.add(const PaqueteriaLimpiada());
        _historialPaqueteriaBloc.add(const HistorialPaqueteriaLimpiado());
        _historialQuinchoBloc.add(const HistorialQuinchoLimpiado());
        _historialCambioUnidadBloc.add(const HistorialCambioUnidadLimpiado());
        _historialPdfSolicitudesBloc.add(
          const HistorialPdfSolicitudesLimpiado(),
        );
      }
      if (state is AuthUnauthenticated ||
          (state is AuthSuccess && state.usuario.rol == Rol.superadmin)) {
        _notificacionesBloc.add(const NotificacionesLimpiadas());
      }
      if (state is AuthUnauthenticated) {
        _funcionesDashboardBloc.add(const FuncionesInvalidadas());
        _metricasDashboardBloc.add(const MetricasDashboardLimpiadas());
        _resumenResidenteBloc.add(const ResumenResidenteLimpiado());
        _miSolicitudResidenteBloc.add(const MiSolicitudLimpiada());
        _votacionesBloc.add(const VotacionesLimpiadas());
      }
      if (state is AuthSuccess && state.usuario.rol != Rol.superadmin) {
        _tenantBloc.add(const TenantResuelto());
      } else if (state is AuthUnauthenticated) {
        _tenantBloc.add(const TenantLimpiado());
      }
    });

    _tenantBloc.stream.listen((state) {
      if (state.status != TenantStatus.listo ||
          state.proyectoActivoId == null) {
        _ultimoProyectoId = null;
        return;
      }
      if (_ultimoProyectoId == state.proyectoActivoId) {
        return;
      }

      _ultimoProyectoId = state.proyectoActivoId;
      _funcionesDashboardBloc.add(const FuncionesInvalidadas());
      _funcionesDashboardBloc.add(const FuncionesSolicitadas());
      _notificacionesBloc.add(const NotificacionesSolicitadas());

      final auth = _authBloc.state;
      if (auth is AuthSuccess && auth.usuario.rol == Rol.administrador) {
        _modulosDashboardBloc.add(const ModulosDashboardSolicitados());
      }
    });

    _configuracionGastoComunBloc.stream.listen((state) {
      if (state.generacionesExitosas == _generacionesGastoComunVistas) {
        return;
      }
      _generacionesGastoComunVistas = state.generacionesExitosas;
      _metricasDashboardBloc.add(const MetricasDashboardRefrescadas());
      final periodo = state.periodo?.periodo;
      if (periodo != null) {
        _metricasGastoComunBloc.add(PeriodoMetricaGenerado(periodo));
      }
    });

    _router = buildRouter(_authBloc, _tenantBloc);
  }

  @override
  void dispose() {
    _authBloc.close();
    _infraestructuraBloc.close();
    _superadminBloc.close();
    _proyectoWizardBloc.close();
    _administradoresBloc.close();
    _tenantBloc.close();
    _modulosDashboardBloc.close();
    _configuracionGastoComunBloc.close();
    _boletasGastoComunBloc.close();
    _metricasGastoComunBloc.close();
    _pagosGastoComunAdminBloc.close();
    _multasGastoComunBloc.close();
    _reportesDiariosBloc.close();
    _historialGastoComunUnidadBloc.close();
    _residenteMiInformacionBloc.close();
    _asistenteAdminBloc.close();
    _asistenteBloc.close();
    _paqueteriaBloc.close();
    _historialPaqueteriaBloc.close();
    _historialQuinchoBloc.close();
    _historialCambioUnidadBloc.close();
    _historialPdfSolicitudesBloc.close();
    _solicitudesResidenteBloc.close();
    _funcionesDashboardBloc.close();
    _metricasDashboardBloc.close();
    _resumenResidenteBloc.close();
    _serviciosBloc.close();
    _empleadosBloc.close();
    _conserjesBloc.close();
    _marketplaceBloc.close();
    _reservasBloc.close();
    _controlAccesoBloc.close();
    _cambioUnidadResidenteBloc.close();
    _comunicadosBloc.close();
    _notificacionesBloc.close();
    _votacionesBloc.close();
    _miSolicitudResidenteBloc.close();
    _registroResidenteBloc.close();
    _solicitarUnidadBloc.close();
    _themeModeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _infraestructuraBloc),
        BlocProvider.value(value: _superadminBloc),
        BlocProvider.value(value: _proyectoWizardBloc),
        BlocProvider.value(value: _administradoresBloc),
        BlocProvider.value(value: _tenantBloc),
        BlocProvider.value(value: _modulosDashboardBloc),
        BlocProvider.value(value: _configuracionGastoComunBloc),
        BlocProvider.value(value: _boletasGastoComunBloc),
        BlocProvider.value(value: _metricasGastoComunBloc),
        BlocProvider.value(value: _pagosGastoComunAdminBloc),
        BlocProvider.value(value: _multasGastoComunBloc),
        BlocProvider.value(value: _reportesDiariosBloc),
        BlocProvider.value(value: _historialGastoComunUnidadBloc),
        BlocProvider.value(value: _residenteMiInformacionBloc),
        BlocProvider.value(value: _asistenteAdminBloc),
        BlocProvider.value(value: _asistenteBloc),
        BlocProvider.value(value: _paqueteriaBloc),
        BlocProvider.value(value: _historialPaqueteriaBloc),
        BlocProvider.value(value: _historialQuinchoBloc),
        BlocProvider.value(value: _historialCambioUnidadBloc),
        BlocProvider.value(value: _historialPdfSolicitudesBloc),
        BlocProvider.value(value: _solicitudesResidenteBloc),
        BlocProvider.value(value: _miSolicitudResidenteBloc),
        BlocProvider.value(value: _solicitarUnidadBloc),
        BlocProvider.value(value: _registroResidenteBloc),
        BlocProvider.value(value: _funcionesDashboardBloc),
        BlocProvider.value(value: _metricasDashboardBloc),
        BlocProvider.value(value: _resumenResidenteBloc),
        BlocProvider.value(value: _serviciosBloc),
        BlocProvider.value(value: _empleadosBloc),
        BlocProvider.value(value: _conserjesBloc),
        BlocProvider.value(value: _marketplaceBloc),
        BlocProvider.value(value: _reservasBloc),
        BlocProvider.value(value: _controlAccesoBloc),
        BlocProvider.value(value: _cambioUnidadResidenteBloc),
        BlocProvider.value(value: _comunicadosBloc),
        BlocProvider.value(value: _notificacionesBloc),
        BlocProvider.value(value: _votacionesBloc),
      ],
      child: ListenableBuilder(
        listenable: _themeModeController,
        builder: (context, _) {
          return ThemeModeScope(
            controller: _themeModeController,
            child: MaterialApp.router(
              title: 'Torre Manager',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: _themeModeController.mode,
              scrollBehavior: const AppScrollBehavior(),
              builder: (context, child) {
                final media = MediaQuery.of(context);
                return MediaQuery(
                  data: media.copyWith(
                    textScaler: media.textScaler.clamp(
                      minScaleFactor: 0.9,
                      maxScaleFactor: 1.3,
                    ),
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              routerConfig: _router,
            ),
          );
        },
      ),
    );
  }
}
