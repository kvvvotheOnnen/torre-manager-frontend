import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/generar_historial_gasto_comun_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/listar_unidades_reporte_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/presentation/bloc/historial_gasto_comun_unidad_bloc.dart';
import 'package:torre_manager_frontend/features/reportes/domain/entities/unidad_reporte.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/auth/domain/entities/usuario.dart';
import 'package:torre_manager_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:torre_manager_frontend/features/auth/domain/usecases/login_usecase.dart';
import 'package:torre_manager_frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/configuracion_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/resumen_alicuotas.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/repositories/gastos_comunes_repository.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/generar_boletas_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/guardar_configuracion_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/guardar_periodo_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/listar_historial_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/obtener_configuracion_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/obtener_periodo_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/bloc/configuracion_gasto_comun_bloc.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/entities/notificacion.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/repositories/notificaciones_repository.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/contar_notificaciones_no_leidas_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/listar_notificaciones_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/marcar_notificacion_leida_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/marcar_todas_notificaciones_leidas_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/presentation/bloc/notificaciones_bloc.dart';
import 'package:torre_manager_frontend/features/reportes/domain/entities/reporte_diario.dart';
import 'package:torre_manager_frontend/features/reportes/domain/repositories/reportes_repository.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/descargar_reporte_diario_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/descargar_reporte_pagos_guardado_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/exportar_pagos_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/listar_reportes_pagos_guardados_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/entities/reporte_pagos_guardado.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/generar_reporte_diario_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/listar_reportes_diarios_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/previsualizar_reporte_diario_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/presentation/bloc/reportes_diarios_bloc.dart';
import 'package:torre_manager_frontend/features/reportes/presentation/screens/reportes_diarios_screen.dart';

class _FakeAuthRepository implements AuthRepositoryInterface {
  @override
  Future<Either<Failure, Usuario>> login(String email, String password) async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, Usuario>> obtenerUsuarioAutenticado() async {
    return const Left(AuthenticationFailure());
  }

  @override
  Future<void> cerrarSesion() async {}
}

class _FakeNotificacionesRepository
    implements NotificacionesRepositoryInterface {
  @override
  Future<Either<Failure, List<Notificacion>>> listar() async => const Right([]);

  @override
  Future<Either<Failure, int>> contarNoLeidas() async => const Right(0);

  @override
  Future<Either<Failure, Notificacion>> marcarLeida(String id) async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, int>> marcarTodasLeidas() async => const Right(0);
}

/// Solo responde la configuración; la pantalla de reportes no usa lo demás.
class _FakeGastosComunesRepository implements GastosComunesRepository {
  @override
  Future<Either<Failure, ConfiguracionGastoComun>>
  obtenerConfiguracion() async {
    return const Right(
      ConfiguracionGastoComun(
        proyectoId: '1',
        diaGeneracion: 1,
        diaCorte: 27,
        tasaFondoReserva: 0,
        tasaInteresMora: 0,
        tarifaM3AguaCaliente: 0,
        configurada: true,
        tarifas: [],
        resumenAlicuotas: ResumenAlicuotas(total: 1, valido: true),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeReportesRepository implements ReportesRepository {
  @override
  Future<Either<Failure, List<ReporteDiario>>> listar({String? fecha}) async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, ReporteDiario>> generar(
    String fecha, {
    bool forzar = false,
  }) async {
    return const Left(ServerFailure('Sin reporte.'));
  }

  @override
  Future<Either<Failure, List<int>>> descargar(String fecha) async {
    return const Right([1]);
  }

  @override
  Future<Either<Failure, List<int>>> previsualizar(String fecha) async {
    return const Right([1]);
  }

  @override
  Future<Either<Failure, List<int>>> exportarPagosGastoComun(
    String periodo,
  ) async {
    return const Right([1]);
  }

  @override
  Future<Either<Failure, List<ReportePagosGuardado>>>
  listarPagosGuardados() async {
    return const Right([
      ReportePagosGuardado(tipo: TipoReportePagos.mensual, clave: '2027-01'),
    ]);
  }

  @override
  Future<Either<Failure, List<int>>> descargarPagoGuardado(
    String tipo,
    String clave,
  ) async {
    return const Right([1]);
  }

  @override
  Future<Either<Failure, List<UnidadReporte>>>
  listarUnidadesGastoComun() async => const Right([]);

  @override
  Future<Either<Failure, List<int>>> historialGastoComunUnidad(
    String unidadId, {
    required String desde,
    required String hasta,
  }) async => const Right([1]);
}

const _usuario = Usuario(
  id: '1',
  nombre: 'Admin Demo',
  correo: 'admin@example.test',
  rol: Rol.administrador,
);

void main() {
  testWidgets('separa el reporte diario y los pagos de gastos comunes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authBloc = AuthBloc(
      LoginUseCase(_FakeAuthRepository()),
      _FakeAuthRepository(),
    );
    final notificaciones = _FakeNotificacionesRepository();
    final notificacionesBloc = NotificacionesBloc(
      listar: ListarNotificacionesUseCase(notificaciones),
      contarNoLeidas: ContarNotificacionesNoLeidasUseCase(notificaciones),
      marcarLeida: MarcarNotificacionLeidaUseCase(notificaciones),
      marcarTodas: MarcarTodasNotificacionesLeidasUseCase(notificaciones),
    );
    final gastos = _FakeGastosComunesRepository();
    final configuracionBloc = ConfiguracionGastoComunBloc(
      obtenerConfiguracion: ObtenerConfiguracionGastoComunUseCase(gastos),
      guardarConfiguracion: GuardarConfiguracionGastoComunUseCase(gastos),
      obtenerPeriodo: ObtenerPeriodoGastoComunUseCase(gastos),
      guardarPeriodo: GuardarPeriodoGastoComunUseCase(gastos),
      generarBoletas: GenerarBoletasGastoComunUseCase(gastos),
      listarHistorial: ListarHistorialGastoComunUseCase(gastos),
    );
    final reportes = _FakeReportesRepository();
    final reportesBloc = ReportesDiariosBloc(
      listar: ListarReportesDiariosUseCase(reportes),
      generar: GenerarReporteDiarioUseCase(reportes),
      descargar: DescargarReporteDiarioUseCase(reportes),
      previsualizar: PrevisualizarReporteDiarioUseCase(reportes),
      exportarPagos: ExportarPagosGastoComunUseCase(reportes),
      listarGuardados: ListarReportesPagosGuardadosUseCase(reportes),
      descargarGuardado: DescargarReportePagosGuardadoUseCase(reportes),
    );
    addTearDown(authBloc.close);
    addTearDown(notificacionesBloc.close);
    addTearDown(configuracionBloc.close);
    addTearDown(reportesBloc.close);
    final historialBloc = HistorialGastoComunUnidadBloc(
      listarUnidades: ListarUnidadesReporteUseCase(reportes),
      generar: GenerarHistorialGastoComunUnidadUseCase(reportes),
    );
    addTearDown(historialBloc.close);

    final router = GoRouter(
      initialLocation: '/admin/modulos/reportes',
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const Scaffold(body: Text('Panel')),
        ),
        GoRoute(
          path: '/admin/modulos/reportes',
          builder: (context, state) =>
              const ReportesDiariosScreen(usuario: _usuario),
        ),
      ],
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<NotificacionesBloc>.value(value: notificacionesBloc),
          BlocProvider<ConfiguracionGastoComunBloc>.value(
            value: configuracionBloc,
          ),
          BlocProvider<ReportesDiariosBloc>.value(value: reportesBloc),
          BlocProvider<HistorialGastoComunUnidadBloc>.value(
            value: historialBloc,
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    // Por defecto: reporte diario, sin la exportación de pagos.
    expect(find.text('Reporte diario'), findsWidgets);
    expect(find.text('Hoy'), findsOneWidget);
    expect(find.text('Vista previa (parcial)'), findsNothing);
    expect(find.text('Descargar reporte'), findsNothing);

    await tester.tap(find.text('Pagos de gastos comunes').first);
    await tester.pumpAndSettle();

    // El período en curso solo tiene vista previa parcial.
    expect(find.text('Vista previa (parcial)'), findsOneWidget);
    expect(find.text('Descargar reporte'), findsNothing);
    expect(find.text('Hoy'), findsNothing);
    expect(find.text('Reportes guardados'), findsOneWidget);
    expect(find.text('Enero 2027'), findsWidgets);

    // Un mes cerrado se descarga desde el reporte guardado.
    await tester.tap(find.byType(DropdownButtonFormField<DateTime>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_mesAnteriorAlEnCurso()).last);
    await tester.pumpAndSettle();

    expect(find.text('Descargar reporte'), findsOneWidget);
    expect(find.text('Vista previa (parcial)'), findsNothing);

    await tester.tap(find.text('Historial por unidad').first);
    await tester.pumpAndSettle();

    expect(find.text('Historial de gasto común por unidad'), findsOneWidget);
    expect(find.text('Generar vista previa'), findsOneWidget);
    expect(find.text('Descargar reporte'), findsNothing);
  });
}

/// Etiqueta del mes anterior al período en curso (corte 27), como la muestra el selector.
String _mesAnteriorAlEnCurso() {
  const meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];
  final hoy = DateTime.now();
  final enCurso = hoy.day >= 27
      ? DateTime(hoy.year, hoy.month + 1)
      : DateTime(hoy.year, hoy.month);
  final anterior = DateTime(enCurso.year, enCurso.month - 1);
  return '${meses[anterior.month - 1]} ${anterior.year}';
}
