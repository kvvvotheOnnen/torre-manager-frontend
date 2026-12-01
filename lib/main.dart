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
import 'features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'features/dashboard/domain/usecases/obtener_modulos_dashboard_usecase.dart';
import 'features/dashboard/presentation/bloc/modulos_dashboard_bloc.dart';
import 'features/dashboard/data/datasources/funciones_dashboard_remote_data_source.dart';
import 'features/dashboard/data/repositories/funciones_dashboard_repository_impl.dart';
import 'features/dashboard/domain/usecases/obtener_funciones_dashboard_usecase.dart';
import 'features/dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import 'features/gastos_comunes/data/datasources/gastos_comunes_remote_data_source.dart';
import 'features/gastos_comunes/data/repositories/gastos_comunes_repository_impl.dart';
import 'features/gastos_comunes/domain/usecases/generar_boletas_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/guardar_configuracion_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/guardar_periodo_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/iniciar_pago_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/listar_historial_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/listar_pagos_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/obtener_configuracion_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/obtener_estado_cuenta_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/obtener_metricas_gasto_comun_usecase.dart';
import 'features/gastos_comunes/domain/usecases/obtener_periodo_gasto_comun_usecase.dart';
import 'features/gastos_comunes/presentation/bloc/boletas_gasto_comun_bloc.dart';
import 'features/gastos_comunes/presentation/bloc/configuracion_gasto_comun_bloc.dart';
import 'features/gastos_comunes/presentation/bloc/metricas_gasto_comun_bloc.dart';
import 'features/gastos_comunes/presentation/bloc/pagos_gasto_comun_admin_bloc.dart';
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
import 'features/paqueteria/data/datasources/paqueteria_remote_data_source.dart';
import 'features/paqueteria/data/repositories/paqueteria_repository_impl.dart';
import 'features/paqueteria/domain/usecases/actualizar_paquete_usecase.dart';
import 'features/paqueteria/domain/usecases/listar_paquetes_usecase.dart';
import 'features/paqueteria/domain/usecases/listar_unidades_usecase.dart';
import 'features/paqueteria/domain/usecases/marcar_paquete_retirado_usecase.dart';
import 'features/paqueteria/domain/usecases/registrar_paquete_usecase.dart';
import 'features/paqueteria/presentation/bloc/paqueteria_bloc.dart';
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
import 'features/marketplace/domain/usecases/listar_mis_publicaciones_usecase.dart';
import 'features/marketplace/domain/usecases/listar_publicaciones_usecase.dart';
import 'features/marketplace/domain/usecases/listar_solicitudes_usecase.dart';
import 'features/marketplace/domain/usecases/marcar_publicacion_vendida_usecase.dart';
import 'features/marketplace/domain/usecases/rechazar_solicitud_usecase.dart';
import 'features/marketplace/domain/usecases/retirar_publicacion_usecase.dart';
import 'features/marketplace/presentation/bloc/marketplace_bloc.dart';
import 'features/notificaciones/data/datasources/notificaciones_remote_data_source.dart';
import 'features/notificaciones/data/repositories/notificaciones_repository_impl.dart';
import 'features/notificaciones/domain/usecases/contar_notificaciones_no_leidas_usecase.dart';
import 'features/notificaciones/domain/usecases/listar_notificaciones_usecase.dart';
import 'features/notificaciones/domain/usecases/marcar_notificacion_leida_usecase.dart';
import 'features/notificaciones/domain/usecases/marcar_todas_notificaciones_leidas_usecase.dart';
import 'features/notificaciones/presentation/bloc/notificaciones_bloc.dart';
import 'features/tenant/presentation/bloc/tenant_bloc.dart';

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
  late final FuncionesDashboardBloc _funcionesDashboardBloc;
  late final ResidenteMiInformacionBloc _residenteMiInformacionBloc;
  late final AsistenteAdminBloc _asistenteAdminBloc;
  late final AsistenteBloc _asistenteBloc;
  late final PaqueteriaBloc _paqueteriaBloc;
  late final SolicitudesResidenteBloc _solicitudesResidenteBloc;
  late final MiSolicitudResidenteBloc _miSolicitudResidenteBloc;
  late final ServiciosBloc _serviciosBloc;
  late final MarketplaceBloc _marketplaceBloc;
  late final RegistroResidenteBloc _registroResidenteBloc;
  late final NotificacionesBloc _notificacionesBloc;
  late final GoRouter _router;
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
    final dio = DioClient(tokenStorage, proyectoActivoStore).dio;
    final apiClient = ApiClient(dio);

    final authDataSource = AuthRemoteDataSource(apiClient);
    final authRepository = AuthRepositoryImpl(authDataSource, tokenStorage);
    final loginUseCase = LoginUseCase(authRepository);

    _authBloc = AuthBloc(loginUseCase, authRepository);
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

    final serviciosDataSource = ServiciosRemoteDataSource(apiClient);
    final serviciosRepository = ServiciosRepositoryImpl(serviciosDataSource);
    _serviciosBloc = ServiciosBloc(
      listar: ListarTrabajadoresUseCase(serviciosRepository),
      crear: CrearTrabajadorUseCase(serviciosRepository),
      actualizar: ActualizarTrabajadorUseCase(serviciosRepository),
      eliminar: EliminarTrabajadorUseCase(serviciosRepository),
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
      }
      if (state is AuthUnauthenticated ||
          (state is AuthSuccess && state.usuario.rol == Rol.superadmin)) {
        _notificacionesBloc.add(const NotificacionesLimpiadas());
      }
      if (state is AuthSuccess && state.usuario.rol != Rol.superadmin) {
        _tenantBloc.add(const TenantResuelto());
      } else if (state is AuthUnauthenticated) {
        _tenantBloc.add(const TenantLimpiado());
      }
    });

    _tenantBloc.stream.listen((state) {
      if (state.status == TenantStatus.listo &&
          state.proyectoActivoId != null) {
        _notificacionesBloc.add(const NotificacionesSolicitadas());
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
    _residenteMiInformacionBloc.close();
    _asistenteAdminBloc.close();
    _asistenteBloc.close();
    _paqueteriaBloc.close();
    _solicitudesResidenteBloc.close();
    _funcionesDashboardBloc.close();
    _serviciosBloc.close();
    _marketplaceBloc.close();
    _notificacionesBloc.close();
    _miSolicitudResidenteBloc.close();
    _registroResidenteBloc.close();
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
        BlocProvider.value(value: _residenteMiInformacionBloc),
        BlocProvider.value(value: _asistenteAdminBloc),
        BlocProvider.value(value: _asistenteBloc),
        BlocProvider.value(value: _paqueteriaBloc),
        BlocProvider.value(value: _solicitudesResidenteBloc),
        BlocProvider.value(value: _miSolicitudResidenteBloc),
        BlocProvider.value(value: _registroResidenteBloc),
        BlocProvider.value(value: _funcionesDashboardBloc),
        BlocProvider.value(value: _serviciosBloc),
        BlocProvider.value(value: _marketplaceBloc),
        BlocProvider.value(value: _notificacionesBloc),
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
