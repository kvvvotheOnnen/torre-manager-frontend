import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/core/router/app_router.dart';
import 'package:torre_manager_frontend/core/tenant/proyecto_activo_store.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/core/widgets/app_shell.dart';
import 'package:torre_manager_frontend/features/auth/domain/entities/usuario.dart';
import 'package:torre_manager_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:torre_manager_frontend/features/auth/domain/usecases/login_usecase.dart';
import 'package:torre_manager_frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/funcion_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/repositories/funciones_dashboard_repository.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/usecases/obtener_funciones_dashboard_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import 'package:torre_manager_frontend/features/residente/domain/entities/mi_informacion.dart';
import 'package:torre_manager_frontend/features/residente/domain/repositories/residente_repository.dart';
import 'package:torre_manager_frontend/features/residente/domain/usecases/obtener_mi_informacion_usecase.dart';
import 'package:torre_manager_frontend/features/residente/presentation/bloc/residente_mi_informacion_bloc.dart';
import 'package:torre_manager_frontend/features/residente/presentation/screens/mi_informacion_screen.dart';
import 'package:torre_manager_frontend/features/residente/presentation/widgets/unidad_vinculada_card.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/entities/proyecto_detalle.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/entities/tipo_condominio.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/repositories/superadmin_repository.dart';
import 'package:torre_manager_frontend/features/tenant/domain/usecases/listar_mis_proyectos_usecase.dart';
import 'package:torre_manager_frontend/features/tenant/presentation/bloc/tenant_bloc.dart';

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

class _FakeFuncionesDashboardRepository
    implements FuncionesDashboardRepository {
  @override
  Future<Either<Failure, List<FuncionDashboard>>> listarFunciones() async {
    return const Right([
      FuncionDashboard(
        id: 'mi_informacion',
        titulo: 'Mi información',
        descripcion: 'Tus datos y unidades vinculadas',
        icono: 'badge',
        capacidades: ['residente.mi_informacion'],
        ambito: AmbitoFuncion.proyecto,
        ruta: AppRoutes.residenteMiInformacion,
      ),
    ]);
  }
}

class _FakeResidenteRepository implements ResidenteRepositoryInterface {
  _FakeResidenteRepository(this.unidades);

  final List<UnidadVinculada> unidades;

  @override
  Future<Either<Failure, MiInformacion>> obtenerMiInformacion() async {
    return Right(MiInformacion(unidades: unidades));
  }
}

class _FakeSuperadminRepository implements SuperadminRepositoryInterface {
  @override
  Future<Either<Failure, List<ProyectoDetalle>>> listarMisProyectos() async {
    return const Right([
      ProyectoDetalle(
        id: '1',
        nombre: 'Proyecto Uno',
        descripcion: null,
        tipoCondominio: TipoCondominio.torres,
        modulos: [],
        instalacionesExtra: [],
        adminIds: [],
        rol: 'propietario',
      ),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemoriaProyectoActivoStore implements ProyectoActivoStore {
  String? valor;

  @override
  Future<void> clear() async => valor = null;

  @override
  Future<String?> readProyectoId() async => valor;

  @override
  Future<void> saveProyectoId(String proyectoId) async => valor = proyectoId;
}

const _segundaUnidad = UnidadVinculada(
  unidad: 'Edificio-1504',
  agrupacion: 'Edificio',
  proyectoId: '1',
  tipoVinculo: 'propietario',
  esActual: true,
  fechaInicio: '2026-01-10',
);

const _unidadOtroProyecto = UnidadVinculada(
  unidad: 'Casa-12',
  agrupacion: 'Condominio',
  proyectoId: '2',
  tipoVinculo: 'propietario',
  esActual: true,
  fechaInicio: '2026-02-01',
);

const _unidadActual = UnidadVinculada(
  unidad: 'Edificio-801',
  agrupacion: 'Edificio',
  proyectoId: '1',
  tipoVinculo: 'propietario',
  esActual: true,
  fechaInicio: '2025-11-17',
);

const _unidadHistorica = UnidadVinculada(
  unidad: 'Edificio-302',
  agrupacion: 'Edificio',
  proyectoId: '1',
  tipoVinculo: 'arrendatario',
  esActual: false,
  fechaInicio: '2024-01-01',
  fechaFin: '2025-06-30',
);

const _usuario = Usuario(
  id: '2',
  nombre: 'Propietario Demo',
  correo: 'propietario@torremanager.test',
  rol: Rol.residente,
);

Future<void> _pumpMiInformacion(
  WidgetTester tester, {
  required List<UnidadVinculada> unidades,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final authRepository = _FakeAuthRepository();
  final authBloc = AuthBloc(LoginUseCase(authRepository), authRepository);
  final funcionesBloc = FuncionesDashboardBloc(
    obtenerFunciones: ObtenerFuncionesDashboardUseCase(
      _FakeFuncionesDashboardRepository(),
    ),
  );
  final informacionBloc = ResidenteMiInformacionBloc(
    obtenerMiInformacionUseCase: ObtenerMiInformacionUseCase(
      _FakeResidenteRepository(unidades),
    ),
  );
  addTearDown(authBloc.close);
  addTearDown(funcionesBloc.close);
  addTearDown(informacionBloc.close);
  final tenantBloc = TenantBloc(
    listarMisProyectosUseCase: ListarMisProyectosUseCase(
      _FakeSuperadminRepository(),
    ),
    proyectoActivoStore: _MemoriaProyectoActivoStore(),
  )..add(const TenantResuelto());
  addTearDown(tenantBloc.close);

  final router = GoRouter(
    initialLocation: AppRoutes.residenteMiInformacion,
    routes: [
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const Scaffold(body: Text('Panel')),
      ),
      GoRoute(
        path: AppRoutes.residenteMiInformacion,
        builder: (context, state) =>
            const MiInformacionScreen(usuario: _usuario),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<FuncionesDashboardBloc>.value(value: funcionesBloc),
        BlocProvider<ResidenteMiInformacionBloc>.value(value: informacionBloc),
        BlocProvider<TenantBloc>.value(value: tenantBloc),
      ],
      child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mantiene la barra lateral y muestra solo la unidad actual', (
    tester,
  ) async {
    await _pumpMiInformacion(
      tester,
      unidades: const [_unidadActual, _unidadHistorica],
    );

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.text('Panel'), findsOneWidget);
    expect(find.text('COMUNIDAD'), findsOneWidget);
    expect(find.text('Propietario Demo'), findsNWidgets(2));
    expect(find.text('Edificio-801'), findsWidgets);
    expect(find.text('Unidad actual'), findsOneWidget);
    expect(find.text('Edificio-302'), findsNothing);
    expect(find.textContaining('Histórico'), findsNothing);
    expect(find.textContaining('históricas'), findsNothing);
  });

  testWidgets(
    'sin unidad actual muestra estado vacío y credencial sin unidad',
    (tester) async {
      await _pumpMiInformacion(tester, unidades: const [_unidadHistorica]);

      expect(find.text('SIN UNIDAD'), findsOneWidget);
      expect(find.text('No tienes una unidad activa'), findsOneWidget);
      expect(find.text('Edificio-302'), findsNothing);
    },
  );

  testWidgets('propietario con varias unidades las ve todas en la misma card', (
    tester,
  ) async {
    await _pumpMiInformacion(
      tester,
      unidades: const [
        _unidadActual,
        _segundaUnidad,
        _unidadHistorica,
        _unidadOtroProyecto,
      ],
    );

    expect(find.text('2 unidades actuales'), findsOneWidget);
    expect(find.text('Unidades'), findsOneWidget);
    expect(find.text('Edificio-801, Edificio-1504'), findsOneWidget);
    expect(find.text('Edificio-801'), findsOneWidget);
    expect(find.text('Edificio-1504'), findsOneWidget);
    expect(find.byType(UnidadVinculadaCard), findsOneWidget);
    expect(find.text('Edificio-302'), findsNothing);
    expect(find.textContaining('Casa-12'), findsNothing);
  });
}
