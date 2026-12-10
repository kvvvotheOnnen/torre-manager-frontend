import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/core/router/app_router.dart';
import 'package:torre_manager_frontend/core/widgets/app_shell.dart';
import 'package:torre_manager_frontend/features/auth/domain/entities/usuario.dart';
import 'package:torre_manager_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:torre_manager_frontend/features/auth/domain/usecases/login_usecase.dart';
import 'package:torre_manager_frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/boleta_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/cambio_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/configuracion_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/estado_cuenta_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/pago_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/pago_iniciado_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/metricas_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/multa_unidad.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/periodo_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/resumen_alicuotas.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/tarifa_clasificacion_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/unidad_multa.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/repositories/gastos_comunes_repository.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/iniciar_pago_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/obtener_estado_cuenta_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/funcion_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/repositories/funciones_dashboard_repository.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/usecases/obtener_funciones_dashboard_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/bloc/boletas_gasto_comun_bloc.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/screens/historial_pagos_gasto_comun_screen.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/screens/mis_gastos_comunes_screen.dart';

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

class _FakeGastosComunesRepository implements GastosComunesRepository {
  _FakeGastosComunesRepository({
    this.boleta = boletaSinMulta,
    this.pagos = const [],
  });

  final BoletaGastoComun boleta;
  final List<PagoGastoComun> pagos;
  bool? ultimoIncluirMultas;

  static const boletaSinMulta = BoletaGastoComun(
    id: '1',
    periodo: '2026-12',
    periodoNombre: 'diciembre 2026',
    unidadPrincipalId: '10',
    unidadIdentificador: 'Torre A-101',
    agrupacion: 'Torre A',
    clasificacionId: null,
    clasificacion: 'Estándar',
    alicuota: 0.4,
    cobroOrdinario: 40000,
    cobroExtraordinario: 8000,
    cobroFondoReserva: 2000,
    cobroConsumo: 0,
    montoUsoInstalaciones: 0,
    montoMultas: 0,
    saldoAnterior: 0,
    interesMora: 0,
    totalMes: 50000,
    totalAPagar: 50000,
    estado: 'pendiente',
  );

  static const boletaConMulta = BoletaGastoComun(
    id: '2',
    periodo: '2026-12',
    periodoNombre: 'diciembre 2026',
    unidadPrincipalId: '10',
    unidadIdentificador: 'Torre A-101',
    agrupacion: 'Torre A',
    clasificacionId: null,
    clasificacion: 'Estándar',
    alicuota: 0.4,
    cobroOrdinario: 40000,
    cobroExtraordinario: 8000,
    cobroFondoReserva: 2000,
    cobroConsumo: 0,
    montoUsoInstalaciones: 0,
    montoMultas: 30000,
    saldoAnterior: 0,
    interesMora: 0,
    totalMes: 50000,
    totalAPagar: 50000,
    estado: 'pendiente',
    totalConMultas: 80000,
    puedePagarSoloGasto: true,
  );

  static const boletaConMultaObligatoria = BoletaGastoComun(
    id: '3',
    periodo: '2026-12',
    periodoNombre: 'diciembre 2026',
    unidadPrincipalId: '10',
    unidadIdentificador: 'Torre A-101',
    agrupacion: 'Torre A',
    clasificacionId: null,
    clasificacion: 'Estándar',
    alicuota: 0.4,
    cobroOrdinario: 40000,
    cobroExtraordinario: 8000,
    cobroFondoReserva: 2000,
    cobroConsumo: 0,
    montoUsoInstalaciones: 0,
    montoMultas: 30000,
    saldoAnterior: 0,
    interesMora: 0,
    totalMes: 50000,
    totalAPagar: 50000,
    estado: 'pendiente',
    totalConMultas: 80000,
    puedePagarSoloGasto: false,
    multasObligatorias: true,
  );

  static const pagoDemo = PagoGastoComun(
    id: 'p1',
    boletaId: '1',
    periodo: '2026-12',
    periodoNombre: 'diciembre 2026',
    unidadPrincipalId: '10',
    unidadIdentificador: 'Torre A-101',
    agrupacion: 'Torre A',
    usuario: 'Residente Demo',
    monto: 50000,
    estado: 'aprobado',
    responseCode: 0,
    estadoTransbank: 'AUTHORIZED',
    authorizationCode: '123456',
    paymentTypeCode: 'VN',
    installmentsNumber: 0,
    cardLast4: '6623',
    transaccionEn: null,
    pagadoEn: null,
    creadoEn: null,
  );

  @override
  Future<Either<Failure, List<BoletaGastoComun>>> listarBoletas() async {
    return Right([boleta]);
  }

  @override
  Future<Either<Failure, EstadoCuentaGastoComun>> obtenerEstadoCuenta() async {
    return Right(
      EstadoCuentaGastoComun(
        boletas: [boleta],
        pagos: pagos,
        multasTotal: boleta.montoMultas,
        multasDetalle: const [],
        atrasos: const [],
        atrasosTotal: 0,
        totalPendiente: boleta.totalConMultas,
        totalPagado: 0,
      ),
    );
  }

  @override
  Future<Either<Failure, PagoIniciadoGastoComun>> iniciarPago(
    String boletaId, {
    bool incluirMultas = false,
  }) async {
    ultimoIncluirMultas = incluirMultas;
    return const Left(ServerFailure('Pago simulado.'));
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

  @override
  Future<Either<Failure, ConfiguracionGastoComun>>
  obtenerConfiguracion() async {
    return const Right(
      ConfiguracionGastoComun(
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
            unidades: 1,
            alicuota: 1,
          ),
        ],
        resumenAlicuotas: ResumenAlicuotas(total: 1, valido: true),
      ),
    );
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
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, PeriodoGastoComun>> obtenerPeriodo(
    String periodo,
  ) async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, PeriodoGastoComun>> guardarPeriodo(
    String periodo, {
    required int totalGastosOrdinarios,
    required int totalGastosExtraordinarios,
  }) async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, PeriodoGastoComun>> generarPeriodo(
    String periodo,
  ) async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, List<CambioGastoComun>>> listarHistorial() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, MetricasGastoComun>> obtenerMetricas({
    String? periodo,
  }) async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }
}

class _FakeFuncionesDashboardRepository
    implements FuncionesDashboardRepository {
  @override
  Future<Either<Failure, List<FuncionDashboard>>> listarFunciones() async {
    return const Right([
      FuncionDashboard(
        id: 'gastos_comunes',
        titulo: 'Gastos comunes',
        descripcion: 'Boletas y pagos de tus unidades',
        icono: 'receipt_long',
        capacidades: ['gastos_comunes.ver'],
        ambito: AmbitoFuncion.proyecto,
        ruta: AppRoutes.residenteGastos,
      ),
    ]);
  }
}

const _usuario = Usuario(
  id: '2',
  nombre: 'Residente Demo',
  correo: 'residente@example.test',
  rol: Rol.residente,
);

void _configurarVista(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _montarPantalla(
  WidgetTester tester,
  _FakeGastosComunesRepository repository, {
  String location = AppRoutes.residenteGastos,
}) async {
  final authBloc = AuthBloc(
    LoginUseCase(_FakeAuthRepository()),
    _FakeAuthRepository(),
  );
  final boletasBloc = BoletasGastoComunBloc(
    obtenerEstadoCuenta: ObtenerEstadoCuentaGastoComunUseCase(repository),
    iniciarPago: IniciarPagoGastoComunUseCase(repository),
  );
  final funcionesBloc = FuncionesDashboardBloc(
    obtenerFunciones: ObtenerFuncionesDashboardUseCase(
      _FakeFuncionesDashboardRepository(),
    ),
  );
  addTearDown(authBloc.close);
  addTearDown(boletasBloc.close);
  addTearDown(funcionesBloc.close);

  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const Scaffold(body: Text('Panel')),
      ),
      GoRoute(
        path: AppRoutes.residenteGastos,
        builder: (context, state) =>
            const MisGastosComunesScreen(usuario: _usuario),
      ),
      GoRoute(
        path: AppRoutes.residenteHistorialGastos,
        builder: (context, state) =>
            const HistorialPagosGastoComunScreen(usuario: _usuario),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<BoletasGastoComunBloc>.value(value: boletasBloc),
        BlocProvider<FuncionesDashboardBloc>.value(value: funcionesBloc),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _abrirDialogoPago(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Pagar').first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra las boletas del residente y su total', (tester) async {
    _configurarVista(tester);
    final repository = _FakeGastosComunesRepository();
    await _montarPantalla(tester, repository);

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.text('Panel'), findsOneWidget);
    expect(find.text('COMUNIDAD'), findsOneWidget);
    expect(find.text('diciembre 2026'), findsOneWidget);
    expect(find.text('Torre A · Torre A-101'), findsOneWidget);
    expect(find.text(r'$50.000'), findsWidgets);
  });

  testWidgets('elige solo gasto, muestra aviso y permite volver', (
    tester,
  ) async {
    _configurarVista(tester);
    final repository = _FakeGastosComunesRepository(
      boleta: _FakeGastosComunesRepository.boletaConMulta,
    );
    await _montarPantalla(tester, repository);
    await _abrirDialogoPago(tester);

    expect(find.text('Total gasto + multa'), findsOneWidget);
    expect(find.text(r'$80.000'), findsWidgets);

    await tester.tap(find.text('Solo gasto común'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('La deuda de multa se traspasará'),
      findsOneWidget,
    );
    expect(repository.ultimoIncluirMultas, isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog).last,
        matching: find.text('Cancelar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total gasto + multa'), findsOneWidget);
    expect(repository.ultimoIncluirMultas, isNull);

    await tester.tap(find.text('Solo gasto común'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entiendo'));
    await tester.pumpAndSettle();

    expect(repository.ultimoIncluirMultas, isFalse);
  });

  testWidgets('inicia pago con gasto común y multa por defecto', (
    tester,
  ) async {
    _configurarVista(tester);
    final repository = _FakeGastosComunesRepository(
      boleta: _FakeGastosComunesRepository.boletaConMulta,
    );
    await _montarPantalla(tester, repository);
    await _abrirDialogoPago(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Pagar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.ultimoIncluirMultas, isTrue);
  });

  testWidgets('no permite solo gasto cuando la multa es obligatoria', (
    tester,
  ) async {
    _configurarVista(tester);
    final repository = _FakeGastosComunesRepository(
      boleta: _FakeGastosComunesRepository.boletaConMultaObligatoria,
    );
    await _montarPantalla(tester, repository);
    await _abrirDialogoPago(tester);

    expect(find.textContaining('obligatoria'), findsOneWidget);

    await tester.tap(find.text('Solo gasto común'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('La deuda de multa se traspasará'),
      findsNothing,
    );
    expect(repository.ultimoIncluirMultas, isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Pagar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.ultimoIncluirMultas, isTrue);
  });

  testWidgets('muestra el historial de pagos en una pantalla aparte', (
    tester,
  ) async {
    _configurarVista(tester);
    final repository = _FakeGastosComunesRepository(
      pagos: const [_FakeGastosComunesRepository.pagoDemo],
    );
    await _montarPantalla(
      tester,
      repository,
      location: AppRoutes.residenteHistorialGastos,
    );

    expect(find.text('Historial de pagos'), findsWidgets);
    expect(find.text('PAGOS REALIZADOS'), findsOneWidget);
    expect(find.textContaining('Torre A-101'), findsWidgets);
    expect(find.text(r'$50.000'), findsWidgets);
  });

  testWidgets('muestra estado vacío cuando no hay pagos', (tester) async {
    _configurarVista(tester);
    final repository = _FakeGastosComunesRepository();
    await _montarPantalla(
      tester,
      repository,
      location: AppRoutes.residenteHistorialGastos,
    );

    expect(find.text('Sin pagos registrados'), findsOneWidget);
  });
}
