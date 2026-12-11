import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:torre_manager_frontend/core/utils/formato_moneda.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/core/tenant/proyecto_activo_store.dart';
import 'package:torre_manager_frontend/core/widgets/charts/donut_chart.dart';
import 'package:torre_manager_frontend/core/widgets/charts/horizontal_bar_chart.dart';
import 'package:torre_manager_frontend/core/widgets/charts/line_chart.dart';
import 'package:torre_manager_frontend/features/auth/domain/entities/usuario.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/metricas_operativas_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/modulo_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/resumen_dashboard_residente.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/repositories/metricas_dashboard_repository.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/usecases/obtener_metricas_dashboard_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/usecases/obtener_modulos_dashboard_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/bloc/metricas_dashboard_bloc.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/bloc/modulos_dashboard_bloc.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/entities/notificacion.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/repositories/notificaciones_repository.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/contar_notificaciones_no_leidas_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/listar_notificaciones_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/marcar_notificacion_leida_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/marcar_todas_notificaciones_leidas_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/presentation/bloc/notificaciones_bloc.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/entities/modulo_sistema.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/entities/proyecto_detalle.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/entities/tipo_condominio.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/repositories/superadmin_repository.dart';
import 'package:torre_manager_frontend/features/tenant/domain/usecases/listar_mis_proyectos_usecase.dart';
import 'package:torre_manager_frontend/features/tenant/presentation/bloc/tenant_bloc.dart';

class _FakeSuperadminRepository implements SuperadminRepositoryInterface {
  @override
  Future<Either<Failure, List<ProyectoDetalle>>> listarMisProyectos() async {
    return const Right([
      ProyectoDetalle(
        id: '1',
        nombre: 'Proyecto Uno',
        descripcion: 'Primero',
        tipoCondominio: TipoCondominio.torres,
        modulos: [ModuloSistema.infraestructura],
        instalacionesExtra: [],
        adminIds: [],
      ),
      ProyectoDetalle(
        id: '2',
        nombre: 'Proyecto Dos',
        descripcion: 'Segundo',
        tipoCondominio: TipoCondominio.casas,
        modulos: [ModuloSistema.infraestructura],
        instalacionesExtra: [],
        adminIds: [],
      ),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDashboardRepository implements DashboardRepository {
  @override
  Future<Either<Failure, List<ModuloDashboard>>> listarModulos() async {
    return const Right([
      ModuloDashboard(
        id: 'infraestructura',
        nombre: 'Infraestructura',
        descripcion: 'Estructura del recinto',
        tipo: TipoModuloDashboard.proyecto,
        habilitado: true,
      ),
      ModuloDashboard(
        id: 'paqueteria',
        nombre: 'Paquetería',
        descripcion: 'Encomiendas',
        tipo: TipoModuloDashboard.general,
        habilitado: true,
      ),
      ModuloDashboard(
        id: 'instalaciones_extra',
        nombre: 'Instalaciones extra',
        descripcion: 'Reserva de instalaciones',
        tipo: TipoModuloDashboard.general,
        habilitado: true,
      ),
      ModuloDashboard(
        id: 'gastos_comunes',
        nombre: 'Gastos comunes',
        descripcion: 'Pago de gastos comunes',
        tipo: TipoModuloDashboard.general,
        habilitado: true,
      ),
      ModuloDashboard(
        id: 'control_acceso',
        nombre: 'Control de acceso',
        descripcion: 'Control de accesos',
        tipo: TipoModuloDashboard.general,
        habilitado: true,
      ),
      ModuloDashboard(
        id: 'registro_conserjes',
        nombre: 'Registro de conserjes',
        descripcion: 'Gestión de conserjes',
        tipo: TipoModuloDashboard.general,
        habilitado: true,
      ),
      ModuloDashboard(
        id: 'modulo_bloqueado',
        nombre: 'Módulo bloqueado',
        descripcion: 'Módulo de prueba',
        tipo: TipoModuloDashboard.proyecto,
        habilitado: false,
      ),
    ]);
  }
}

class _FakeMetricasDashboardRepository implements MetricasDashboardRepository {
  static int llamadas = 0;

  @override
  Future<Either<Failure, MetricasOperativasDashboard>>
  obtenerOperativas() async {
    llamadas++;
    return const Right(
      MetricasOperativasDashboard(
        gastosComunes: MetricasGastosComunesDashboard(
          periodo: '2026-12',
          periodoNombre: 'Diciembre 2026',
          totalUnidades: 10,
          unidadesPagadas: 7,
          porcentajePagado: 70,
          montoRecaudado: 7000,
          montoEmitido: 10000,
          montoGastosOrdinarios: 8000,
          recaudacion: [
            MetricasRecaudacionDashboard(
              periodo: '2026-11',
              nombre: 'Noviembre 2026',
              montoRecaudado: 6000,
              unidadesPagadas: 6,
              totalUnidades: 10,
            ),
            MetricasRecaudacionDashboard(
              periodo: '2026-12',
              nombre: 'Diciembre 2026',
              montoRecaudado: 7000,
              unidadesPagadas: 7,
              totalUnidades: 10,
            ),
          ],
        ),
        votaciones: MetricasVotacionesDashboard(
          activas: 2,
          programadas: 1,
          cerradas: 3,
          totalVotos: 12,
        ),
        unidades: MetricasUnidadesDashboard(
          total: 10,
          conResidentes: 8,
          sinResidentes: 2,
        ),
        reservasPendientes: 3,
        paquetesPendientes: 4,
        publicacionesPendientes: 2,
        solicitudesResidentesPendientes: 5,
        recaudacionReservas: MetricasRecaudacionReservasDashboard(
          periodo: '2026-12',
          periodoNombre: 'Diciembre 2026',
          montoRecaudado: 30000,
          pagos: 1,
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, ResumenDashboardResidente>>
  obtenerResumenResidente() async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }
}

class _FakeNotificacionesRepository
    implements NotificacionesRepositoryInterface {
  @override
  Future<Either<Failure, List<Notificacion>>> listar() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, int>> contarNoLeidas() async => const Right(0);

  @override
  Future<Either<Failure, Notificacion>> marcarLeida(String id) async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, int>> marcarTodasLeidas() async => const Right(0);
}

class _MemoriaProyectoActivoStore implements ProyectoActivoStore {
  String? _proyectoId;

  @override
  Future<void> clear() async {
    _proyectoId = null;
  }

  @override
  Future<String?> readProyectoId() async => _proyectoId;

  @override
  Future<void> saveProyectoId(String proyectoId) async {
    _proyectoId = proyectoId;
  }
}

const _usuario = Usuario(
  id: '1',
  nombre: 'Admin Demo',
  correo: 'admin@example.test',
  rol: Rol.administrador,
);

Future<
  ({
    TenantBloc tenantBloc,
    ModulosDashboardBloc modulosBloc,
    MetricasDashboardBloc metricasBloc,
    NotificacionesBloc notificacionesBloc,
  })
>
_crearBlocs() async {
  final tenantBloc = TenantBloc(
    listarMisProyectosUseCase: ListarMisProyectosUseCase(
      _FakeSuperadminRepository(),
    ),
    proyectoActivoStore: _MemoriaProyectoActivoStore(),
  );
  final modulosBloc = ModulosDashboardBloc(
    obtenerModulosUseCase: ObtenerModulosDashboardUseCase(
      _FakeDashboardRepository(),
    ),
  );
  final metricasBloc = MetricasDashboardBloc(
    obtenerMetricas: ObtenerMetricasDashboardUseCase(
      _FakeMetricasDashboardRepository(),
    ),
  );

  final resolucion = tenantBloc.stream.firstWhere(
    (state) => state.status == TenantStatus.seleccionPendiente,
  );
  tenantBloc.add(const TenantResuelto());
  await resolucion;

  final seleccion = tenantBloc.stream.firstWhere(
    (state) => state.status == TenantStatus.listo,
  );
  tenantBloc.add(const TenantProyectoSeleccionado('1'));
  await seleccion;

  final notificacionesBloc = NotificacionesBloc(
    listar: ListarNotificacionesUseCase(_FakeNotificacionesRepository()),
    contarNoLeidas: ContarNotificacionesNoLeidasUseCase(
      _FakeNotificacionesRepository(),
    ),
    marcarLeida: MarcarNotificacionLeidaUseCase(
      _FakeNotificacionesRepository(),
    ),
    marcarTodas: MarcarTodasNotificacionesLeidasUseCase(
      _FakeNotificacionesRepository(),
    ),
  );

  return (
    tenantBloc: tenantBloc,
    modulosBloc: modulosBloc,
    metricasBloc: metricasBloc,
    notificacionesBloc: notificacionesBloc,
  );
}

late GoRouter _router;

Widget _app(
  TenantBloc tenantBloc,
  ModulosDashboardBloc modulosBloc,
  MetricasDashboardBloc metricasBloc,
  NotificacionesBloc notificacionesBloc,
) {
  final router = _router = GoRouter(
    initialLocation: '/dashboard',
    routes: [
      GoRoute(
        path: '/dashboard',
        builder: (context, state) =>
            const AdminDashboardScreen(usuario: _usuario),
      ),
      GoRoute(
        path: '/modulo',
        builder: (context, state) => const Scaffold(body: Text('Modulo')),
      ),
    ],
  );

  return MultiBlocProvider(
    providers: [
      BlocProvider<TenantBloc>.value(value: tenantBloc),
      BlocProvider<ModulosDashboardBloc>.value(value: modulosBloc),
      BlocProvider<MetricasDashboardBloc>.value(value: metricasBloc),
      BlocProvider<NotificacionesBloc>.value(value: notificacionesBloc),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  testWidgets('desktop muestra sidebar, usuario, selector y módulos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final blocs = await _crearBlocs();
    addTearDown(blocs.tenantBloc.close);
    addTearDown(blocs.modulosBloc.close);
    addTearDown(blocs.metricasBloc.close);
    addTearDown(blocs.notificacionesBloc.close);

    await tester.pumpWidget(
      _app(
        blocs.tenantBloc,
        blocs.modulosBloc,
        blocs.metricasBloc,
        blocs.notificacionesBloc,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Bienvenido, Admin Demo'), findsOneWidget);
    expect(find.text('NAVEGACIÓN'), findsOneWidget);
    expect(find.text('MÓDULOS DEL PROYECTO'), findsOneWidget);
    expect(find.text('MÓDULOS GENERALES'), findsOneWidget);
    expect(find.text('Infraestructura'), findsNothing);
    expect(find.text('Paquetería'), findsWidgets);
    expect(find.text('Instalaciones extra'), findsWidgets);
    expect(find.text('Gastos comunes'), findsWidgets);
    expect(find.text('Control de acceso'), findsWidgets);
    expect(find.text('RESUMEN OPERATIVO'), findsOneWidget);
    expect(find.text('GASTOS COMUNES'), findsOneWidget);
    expect(find.text('VOTACIONES'), findsOneWidget);
    expect(find.text('UNIDADES Y RESIDENTES'), findsOneWidget);
    expect(find.text('PENDIENTES DE OPERACIÓN'), findsOneWidget);
    expect(find.text('Reservas por aprobar'), findsOneWidget);
    expect(find.text('Paquetes sin retirar'), findsOneWidget);
    expect(find.text('Marketplace por aprobar'), findsOneWidget);
    expect(find.text('Solicitudes de residentes'), findsOneWidget);
    expect(find.text('Instalaciones extra'), findsWidgets);
    expect(find.text('Recaudado en Diciembre 2026'), findsOneWidget);
    expect(find.text(formatearPrecio(30000)), findsOneWidget);
    expect(find.text('1 pago aprobado'), findsOneWidget);
    expect(find.byType(DonutChart), findsNWidgets(3));
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.byType(HorizontalBarChart), findsOneWidget);
    expect(find.text('habilitados'), findsNothing);
  });

  testWidgets('al volver de un módulo recarga las métricas', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final blocs = await _crearBlocs();
    addTearDown(blocs.tenantBloc.close);
    addTearDown(blocs.modulosBloc.close);
    addTearDown(blocs.metricasBloc.close);
    addTearDown(blocs.notificacionesBloc.close);

    await tester.pumpWidget(
      _app(
        blocs.tenantBloc,
        blocs.modulosBloc,
        blocs.metricasBloc,
        blocs.notificacionesBloc,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final inicial = _FakeMetricasDashboardRepository.llamadas;
    expect(blocs.metricasBloc.state.status, MetricasDashboardStatus.cargado);

    _router.push('/modulo');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Modulo'), findsOneWidget);
    expect(_FakeMetricasDashboardRepository.llamadas, inicial);

    _router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(_FakeMetricasDashboardRepository.llamadas, inicial + 1);
    expect(find.text('Bienvenido, Admin Demo'), findsOneWidget);
  });

  testWidgets('móvil usa drawer para acceder a los módulos', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final blocs = await _crearBlocs();
    addTearDown(blocs.tenantBloc.close);
    addTearDown(blocs.modulosBloc.close);
    addTearDown(blocs.metricasBloc.close);
    addTearDown(blocs.notificacionesBloc.close);

    await tester.pumpWidget(
      _app(
        blocs.tenantBloc,
        blocs.modulosBloc,
        blocs.metricasBloc,
        blocs.notificacionesBloc,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('MÓDULOS DEL PROYECTO'), findsNothing);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('MÓDULOS DEL PROYECTO'), findsOneWidget);
    expect(find.text('MÓDULOS GENERALES'), findsOneWidget);
  });
}
