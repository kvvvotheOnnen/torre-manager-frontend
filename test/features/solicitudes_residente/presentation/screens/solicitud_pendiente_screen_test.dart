import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/auth/domain/entities/usuario.dart';
import 'package:torre_manager_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:torre_manager_frontend/features/auth/domain/usecases/login_usecase.dart';
import 'package:torre_manager_frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/domain/entities/solicitud_residente.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/domain/repositories/solicitudes_residente_repository.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/domain/usecases/listar_mis_solicitudes_usecase.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/presentation/bloc/mi_solicitud_residente_bloc.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/presentation/screens/solicitud_pendiente_screen.dart';

const _pendiente = SolicitudResidente(
  id: '1',
  proyectoId: '1',
  unidadPrincipalId: '9',
  unidad: 'Torre A-101',
  agrupacion: 'Torre A',
  tipoSolicitud: TipoSolicitud.propietario,
  origen: OrigenSolicitud.autoregistro,
  estado: EstadoSolicitud.pendiente,
  personas: [],
  instalaciones: [],
  createdAt: '2026-12-04 10:00:00',
);

class _FakeAuthRepository implements AuthRepositoryInterface {
  bool logoutLlamado = false;

  static const _usuario = Usuario(
    id: '1',
    nombre: 'Residente Pendiente',
    correo: 'residente@test.cl',
    rol: Rol.residente,
  );

  @override
  Future<Either<Failure, Usuario>> login(String email, String password) async {
    return const Right(_usuario);
  }

  @override
  Future<Either<Failure, Usuario>> obtenerUsuarioAutenticado() async {
    return const Right(_usuario);
  }

  @override
  Future<void> cerrarSesion() async {
    logoutLlamado = true;
  }
}

class _FakeSolicitudesRepository implements SolicitudesResidenteRepository {
  _FakeSolicitudesRepository([this.mias = const [_pendiente]]);

  final List<SolicitudResidente> mias;

  @override
  Future<Either<Failure, List<SolicitudResidente>>> listarMias() async {
    return Right(mias);
  }

  @override
  Future<Either<Failure, List<SolicitudResidente>>> listarPendientes() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, List<SolicitudResidente>>> listarHistorial() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, SolicitudResidente>> aprobar(String id) async {
    return const Right(_pendiente);
  }

  @override
  Future<Either<Failure, SolicitudResidente>> rechazar(
    String id,
    String motivo,
  ) async {
    return const Right(_pendiente);
  }
}

const _aprobada = SolicitudResidente(
  id: '2',
  proyectoId: '1',
  unidadPrincipalId: '9',
  unidad: 'Torre A-101',
  agrupacion: 'Torre A',
  tipoSolicitud: TipoSolicitud.arrendatario,
  origen: OrigenSolicitud.autoregistro,
  estado: EstadoSolicitud.aprobada,
  personas: [],
  instalaciones: [],
  createdAt: '2026-12-04 10:00:00',
);

Future<void> _montar(WidgetTester tester, List<SolicitudResidente> mias) async {
  final authRepository = _FakeAuthRepository();
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(LoginUseCase(authRepository), authRepository),
        ),
        BlocProvider(
          create: (_) => MiSolicitudResidenteBloc(
            ListarMisSolicitudesUseCase(_FakeSolicitudesRepository(mias)),
          ),
        ),
      ],
      child: const MaterialApp(home: SolicitudPendienteScreen()),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  for (final caso in {
    'con la solicitud ya aprobada': [_aprobada],
    'sin solicitud registrada': <SolicitudResidente>[],
  }.entries) {
    testWidgets('residente sin unidad ${caso.key} ve el estado huérfano', (
      tester,
    ) async {
      await _montar(tester, caso.value);

      expect(find.text('No tienes una unidad vinculada'), findsOneWidget);
      expect(find.textContaining('pide a la administración'), findsOneWidget);
      expect(find.text('Actualizar'), findsOneWidget);
      expect(find.text('Volver al inicio de sesión'), findsOneWidget);
      expect(find.text('Tu solicitud fue aprobada'), findsNothing);
      expect(find.textContaining('Cuando envíes tu solicitud'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('muestra el botón para volver al login y cierra sesión', (
    tester,
  ) async {
    final authRepository = _FakeAuthRepository();
    final authBloc = AuthBloc(LoginUseCase(authRepository), authRepository);
    final solicitudesBloc = MiSolicitudResidenteBloc(
      ListarMisSolicitudesUseCase(_FakeSolicitudesRepository()),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authBloc),
          BlocProvider.value(value: solicitudesBloc),
        ],
        child: const MaterialApp(home: SolicitudPendienteScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Estamos revisando su solicitud'), findsOneWidget);
    expect(find.text('Volver al inicio de sesión'), findsOneWidget);

    await tester.tap(find.text('Volver al inicio de sesión'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Cerrar sesión'), findsOneWidget);
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(authRepository.logoutLlamado, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('el back del sistema pide confirmación antes de salir', (
    tester,
  ) async {
    final authRepository = _FakeAuthRepository();
    final authBloc = AuthBloc(LoginUseCase(authRepository), authRepository);
    final solicitudesBloc = MiSolicitudResidenteBloc(
      ListarMisSolicitudesUseCase(_FakeSolicitudesRepository()),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authBloc),
          BlocProvider.value(value: solicitudesBloc),
        ],
        child: const MaterialApp(home: SolicitudPendienteScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Cerrar sesión'), findsOneWidget);
    expect(authRepository.logoutLlamado, isFalse);

    await tester.tap(find.text('Cancelar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Cerrar sesión'), findsNothing);
    expect(authRepository.logoutLlamado, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
