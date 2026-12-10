import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/auth/domain/entities/usuario.dart';
import 'package:torre_manager_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:torre_manager_frontend/features/auth/domain/usecases/login_usecase.dart';
import 'package:torre_manager_frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/boleta_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/cambio_campo_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/cambio_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/configuracion_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/estado_cuenta_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/metricas_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/multa_unidad.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/pago_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/pago_iniciado_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/periodo_metrica_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/punto_recaudacion_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/periodo_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/resumen_alicuotas.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/tarifa_clasificacion_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/unidad_multa.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/repositories/gastos_comunes_repository.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/generar_boletas_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/guardar_configuracion_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/guardar_periodo_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/listar_historial_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/obtener_configuracion_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/obtener_metricas_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/obtener_periodo_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/bloc/configuracion_gasto_comun_bloc.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/bloc/metricas_gasto_comun_bloc.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/screens/gastos_comunes_screen.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/entities/notificacion.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/repositories/notificaciones_repository.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/contar_notificaciones_no_leidas_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/listar_notificaciones_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/marcar_notificacion_leida_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/domain/usecases/marcar_todas_notificaciones_leidas_usecase.dart';
import 'package:torre_manager_frontend/features/notificaciones/presentation/bloc/notificaciones_bloc.dart';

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

class _FakeGastosComunesRepository implements GastosComunesRepository {
  _FakeGastosComunesRepository({this.sinPeriodos = false});

  final bool sinPeriodos;
  static const configuracion = ConfiguracionGastoComun(
    proyectoId: '1',
    diaGeneracion: 5,
    tasaFondoReserva: 0.05,
    tasaInteresMora: 0.015,
    tarifaM3AguaCaliente: 0,
    configurada: true,
    tarifas: [
      TarifaClasificacionGastoComun(
        clasificacionId: null,
        nombre: 'Estándar',
        unidades: 31,
        alicuota: 0.023166,
      ),
      TarifaClasificacionGastoComun(
        clasificacionId: '2',
        nombre: 'Mediano',
        unidades: 8,
        alicuota: 0.025097,
      ),
      TarifaClasificacionGastoComun(
        clasificacionId: '1',
        nombre: 'Grande',
        unidades: 3,
        alicuota: 0.027026,
      ),
    ],
    resumenAlicuotas: ResumenAlicuotas(total: 1, valido: true),
  );

  static const periodoDemo = PeriodoGastoComun(
    id: null,
    periodo: '2026-12',
    periodoNombre: 'diciembre 2026',
    totalGastosOrdinarios: 0,
    totalGastosExtraordinarios: 0,
    tasaFondoReserva: 0.05,
    tasaInteresMora: 0.015,
    tarifaM3AguaCaliente: 0,
    estado: 'borrador',
    generadoEn: null,
    generadoPor: null,
    boletasGeneradas: 0,
    existe: false,
  );

  @override
  Future<Either<Failure, ConfiguracionGastoComun>>
  obtenerConfiguracion() async {
    return const Right(configuracion);
  }

  @override
  Future<Either<Failure, ConfiguracionGastoComun>> guardarConfiguracion({
    required int diaGeneracion,
    int diaCorte = 27,
    required double tasaFondoReserva,
    required double tasaInteresMora,
    required double tarifaM3AguaCaliente,
    required List<({String? clasificacionId, double alicuota})> tarifas,
  }) async {
    return const Right(configuracion);
  }

  @override
  Future<Either<Failure, PeriodoGastoComun>> obtenerPeriodo(
    String periodo,
  ) async {
    return const Right(periodoDemo);
  }

  @override
  Future<Either<Failure, PeriodoGastoComun>> guardarPeriodo(
    String periodo, {
    required int totalGastosOrdinarios,
    required int totalGastosExtraordinarios,
  }) async {
    return const Right(periodoDemo);
  }

  @override
  Future<Either<Failure, PeriodoGastoComun>> generarPeriodo(
    String periodo,
  ) async {
    return const Right(periodoDemo);
  }

  @override
  Future<Either<Failure, List<CambioGastoComun>>> listarHistorial() async {
    return Right([
      CambioGastoComun(
        id: '1',
        usuario: 'Admin Demo',
        tipo: 'configuracion',
        resumen: 'Actualizó la configuración general.',
        creadoEn: DateTime(2026, 12, 1, 18, 40),
        cambios: const [
          CambioCampoGastoComun(
            campo: 'dia_generacion',
            etiqueta: 'Día de generación',
            antes: 5,
            despues: 10,
            formato: 'entero',
          ),
          CambioCampoGastoComun(
            campo: 'alicuota:estandar',
            etiqueta: 'Alícuota Estándar',
            antes: 2.3166,
            despues: 2.5,
            formato: 'porcentaje',
          ),
        ],
      ),
    ]);
  }

  @override
  Future<Either<Failure, List<BoletaGastoComun>>> listarBoletas() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, MetricasGastoComun>> obtenerMetricas({
    String? periodo,
  }) async {
    if (sinPeriodos) {
      return const Right(
        MetricasGastoComun(
          periodoSeleccionado: null,
          periodoNombre: null,
          totalUnidades: 42,
          unidadesPagadas: 0,
          porcentajePagado: 0,
          montoRecaudado: 0,
          montoEmitido: 0,
          montoGastosOrdinarios: 0,
          periodos: [],
          recaudacion: [],
        ),
      );
    }

    return const Right(
      MetricasGastoComun(
        periodoSeleccionado: '2026-12',
        periodoNombre: 'diciembre 2026',
        totalUnidades: 42,
        unidadesPagadas: 21,
        porcentajePagado: 50,
        montoRecaudado: 1050000,
        montoEmitido: 2100000,
        montoGastosOrdinarios: 2000000,
        periodos: [
          PeriodoMetricaGastoComun(
            periodo: '2026-12',
            nombre: 'diciembre 2026',
          ),
        ],
        recaudacion: [
          PuntoRecaudacionGastoComun(
            periodo: '2026-12',
            nombre: 'diciembre 2026',
            montoRecaudado: 1050000,
            unidadesPagadas: 21,
            totalUnidades: 42,
          ),
        ],
      ),
    );
  }

  @override
  Future<Either<Failure, EstadoCuentaGastoComun>> obtenerEstadoCuenta() async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, PagoIniciadoGastoComun>> iniciarPago(
    String boletaId, {
    bool incluirMultas = false,
  }) async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, List<PagoGastoComun>>> listarPagosAdmin({
    String? periodo,
    String? estado,
  }) async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, List<UnidadMulta>>> listarUnidadesMulta({
    String? busqueda,
  }) async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, List<MultaUnidad>>> listarMultas() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, List<MultaUnidad>>> listarHistorialMultas() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, MultaUnidad>> crearMulta({
    required String unidadPrincipalId,
    required int monto,
    required String motivo,
  }) async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, void>> eliminarMulta(String multaId) async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }
}

const _usuario = Usuario(
  id: '1',
  nombre: 'Admin Demo',
  correo: 'admin@example.test',
  rol: Rol.administrador,
);

Widget _app(
  AuthBloc authBloc,
  NotificacionesBloc notificacionesBloc,
  ConfiguracionGastoComunBloc configuracionBloc,
  MetricasGastoComunBloc metricasBloc,
) {
  final router = GoRouter(
    initialLocation: '/admin/modulos/gastos_comunes',
    routes: [
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const Scaffold(body: Text('Panel')),
      ),
      GoRoute(
        path: '/admin/modulos/gastos_comunes',
        builder: (context, state) =>
            const GastosComunesScreen(usuario: _usuario),
      ),
    ],
  );

  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>.value(value: authBloc),
      BlocProvider<NotificacionesBloc>.value(value: notificacionesBloc),
      BlocProvider<ConfiguracionGastoComunBloc>.value(value: configuracionBloc),
      BlocProvider<MetricasGastoComunBloc>.value(value: metricasBloc),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

ConfiguracionGastoComunBloc _configuracionBloc() {
  final repository = _FakeGastosComunesRepository();

  return ConfiguracionGastoComunBloc(
    obtenerConfiguracion: ObtenerConfiguracionGastoComunUseCase(repository),
    guardarConfiguracion: GuardarConfiguracionGastoComunUseCase(repository),
    obtenerPeriodo: ObtenerPeriodoGastoComunUseCase(repository),
    guardarPeriodo: GuardarPeriodoGastoComunUseCase(repository),
    generarBoletas: GenerarBoletasGastoComunUseCase(repository),
    listarHistorial: ListarHistorialGastoComunUseCase(repository),
  );
}

MetricasGastoComunBloc _metricasBloc({bool sinPeriodos = false}) {
  return MetricasGastoComunBloc(
    obtenerMetricas: ObtenerMetricasGastoComunUseCase(
      _FakeGastosComunesRepository(sinPeriodos: sinPeriodos),
    ),
  );
}

NotificacionesBloc _notificacionesBloc() {
  return NotificacionesBloc(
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
}

AuthBloc _authBloc() {
  return AuthBloc(LoginUseCase(_FakeAuthRepository()), _FakeAuthRepository());
}

void main() {
  testWidgets('muestra métricas y las secciones del panel', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authBloc = _authBloc();
    final notificacionesBloc = _notificacionesBloc();
    final configuracionBloc = _configuracionBloc();
    final metricasBloc = _metricasBloc();
    addTearDown(authBloc.close);
    addTearDown(notificacionesBloc.close);
    addTearDown(configuracionBloc.close);
    addTearDown(metricasBloc.close);

    await tester.pumpWidget(
      _app(authBloc, notificacionesBloc, configuracionBloc, metricasBloc),
    );
    await tester.pump();

    expect(find.text('Unidades totales'), findsOneWidget);
    expect(find.text('Unidades pagadas'), findsOneWidget);
    expect(find.text('Monto recaudado'), findsOneWidget);
    expect(find.text('DINERO RECAUDADO'), findsOneWidget);
    expect(find.text('RECAUDADO VS GASTOS HECHOS'), findsOneWidget);
    expect(find.text('Gastos hechos'), findsOneWidget);
    expect(find.text('DÉFICIT'), findsOneWidget);
    expect(find.text('Configuración del gasto común'), findsWidgets);
    expect(find.text('Historial de cambios'), findsWidgets);
    expect(find.text('Visor de pagos'), findsWidgets);
  });

  testWidgets('muestra estado vacío cuando no hay períodos generados', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authBloc = _authBloc();
    final notificacionesBloc = _notificacionesBloc();
    final configuracionBloc = _configuracionBloc();
    final metricasBloc = _metricasBloc(sinPeriodos: true);
    addTearDown(authBloc.close);
    addTearDown(notificacionesBloc.close);
    addTearDown(configuracionBloc.close);
    addTearDown(metricasBloc.close);

    await tester.pumpWidget(
      _app(authBloc, notificacionesBloc, configuracionBloc, metricasBloc),
    );
    await tester.pump();

    expect(find.text('Aún no hay boletas generadas'), findsOneWidget);
    expect(find.textContaining('42 unidad'), findsOneWidget);
  });

  testWidgets('la sección de configuración muestra el formulario', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authBloc = _authBloc();
    final notificacionesBloc = _notificacionesBloc();
    final configuracionBloc = _configuracionBloc();
    final metricasBloc = _metricasBloc();
    addTearDown(authBloc.close);
    addTearDown(notificacionesBloc.close);
    addTearDown(configuracionBloc.close);
    addTearDown(metricasBloc.close);

    await tester.pumpWidget(
      _app(authBloc, notificacionesBloc, configuracionBloc, metricasBloc),
    );
    await tester.pump();

    await tester.tap(find.text('Configuración del gasto común').first);
    await tester.pumpAndSettle();

    expect(find.text('CONFIGURACIÓN GENERAL'), findsOneWidget);
    expect(find.text('ALÍCUOTAS POR TIPO DE UNIDAD'), findsOneWidget);
    expect(find.text('PERÍODO MENSUAL'), findsOneWidget);
    expect(find.byIcon(Icons.help_outline_rounded), findsNWidgets(3));

    await tester.tap(find.byIcon(Icons.help_outline_rounded).first);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Aquí defines el día del mes'), findsOneWidget);
  });

  testWidgets('actualiza el total de alícuotas al escribir con coma o punto', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authBloc = _authBloc();
    final notificacionesBloc = _notificacionesBloc();
    final configuracionBloc = _configuracionBloc();
    final metricasBloc = _metricasBloc();
    addTearDown(authBloc.close);
    addTearDown(notificacionesBloc.close);
    addTearDown(configuracionBloc.close);
    addTearDown(metricasBloc.close);

    await tester.pumpWidget(
      _app(authBloc, notificacionesBloc, configuracionBloc, metricasBloc),
    );
    await tester.pump();

    await tester.tap(find.text('Configuración del gasto común').first);
    await tester.pumpAndSettle();

    final estandar = find.byKey(const ValueKey('alicuota-estandar'));
    final mediano = find.byKey(const ValueKey('alicuota-2'));
    final grande = find.byKey(const ValueKey('alicuota-1'));

    await tester.ensureVisible(estandar);
    await tester.enterText(estandar, '2,3166');
    await tester.ensureVisible(mediano);
    await tester.enterText(mediano, '2.5097');
    await tester.ensureVisible(grande);
    await tester.enterText(grande, '2,7026');
    await tester.pump();

    expect(find.text('100,00%'), findsOneWidget);

    await tester.ensureVisible(estandar);
    await tester.enterText(estandar, '2,0');
    await tester.pump();

    expect(find.text('100,00%'), findsNothing);

    final generar = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Generar ahora'),
    );
    expect(generar.onPressed, isNull);
  });

  testWidgets('el historial despliega el antes y después de cada campo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authBloc = _authBloc();
    final notificacionesBloc = _notificacionesBloc();
    final configuracionBloc = _configuracionBloc();
    final metricasBloc = _metricasBloc();
    addTearDown(authBloc.close);
    addTearDown(notificacionesBloc.close);
    addTearDown(configuracionBloc.close);
    addTearDown(metricasBloc.close);

    await tester.pumpWidget(
      _app(authBloc, notificacionesBloc, configuracionBloc, metricasBloc),
    );
    await tester.pump();

    await tester.tap(find.text('Historial de cambios').first);
    await tester.pumpAndSettle();

    expect(find.text('Actualizó la configuración general.'), findsOneWidget);
    expect(find.text('Ver cambios (2)'), findsOneWidget);

    await tester.tap(find.text('Ver cambios (2)'));
    await tester.pumpAndSettle();

    expect(find.text('Día de generación'), findsOneWidget);
    expect(find.text('Alícuota Estándar'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('2,3166%'), findsOneWidget);
    expect(find.text('2,5%'), findsOneWidget);
  });
}
