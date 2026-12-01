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

const _usuario = Usuario(
  id: '1',
  nombre: 'Admin Demo',
  correo: 'admin@example.test',
  rol: Rol.administrador,
);

Widget _app(AuthBloc authBloc, NotificacionesBloc notificacionesBloc) {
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
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  testWidgets('muestra métricas no disponibles y las secciones del panel', (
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
    addTearDown(authBloc.close);
    addTearDown(notificacionesBloc.close);

    await tester.pumpWidget(_app(authBloc, notificacionesBloc));
    await tester.pump();

    expect(find.text('Métricas no disponibles'), findsOneWidget);
    expect(find.text('Configuración del gasto común'), findsWidgets);
    expect(find.text('Historial de cambios'), findsWidgets);
    expect(find.text('Visor de pagos'), findsWidgets);
  });

  testWidgets('al seleccionar una sección muestra su estado de preparación', (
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
    addTearDown(authBloc.close);
    addTearDown(notificacionesBloc.close);

    await tester.pumpWidget(_app(authBloc, notificacionesBloc));
    await tester.pump();

    await tester.tap(find.text('Configuración del gasto común').first);
    await tester.pump();

    expect(find.text('EN PREPARACIÓN'), findsOneWidget);
    expect(
      find.text(
        'Esta sección estará disponible en una próxima entrega del módulo.',
      ),
      findsOneWidget,
    );
  });
}
