import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/registro_residente/domain/entities/registro_residente.dart';
import 'package:torre_manager_frontend/features/registro_residente/domain/repositories/registro_residente_repository.dart';
import 'package:torre_manager_frontend/features/registro_residente/domain/usecases/listar_proyectos_registro_usecase.dart';
import 'package:torre_manager_frontend/features/registro_residente/domain/usecases/listar_unidades_registro_usecase.dart';
import 'package:torre_manager_frontend/features/registro_residente/domain/usecases/registrar_solicitud_residente_usecase.dart';
import 'package:torre_manager_frontend/features/registro_residente/presentation/bloc/registro_residente_bloc.dart';
import 'package:torre_manager_frontend/features/registro_residente/presentation/screens/registro_wizard_screen.dart';

const _proyecto = ProyectoRegistro(id: '1', nombre: 'Condominio Demo');

class _FakeRepository implements RegistroResidenteRepository {
  @override
  Future<Either<Failure, List<ProyectoRegistro>>> listarProyectos() async =>
      const Right([_proyecto]);

  @override
  Future<Either<Failure, List<UnidadRegistro>>> listarUnidades(
    String proyectoId,
  ) async => const Right([]);

  @override
  Future<Either<Failure, String>> registrar(
    SolicitudRegistro solicitud,
  ) async => const Right('Solicitud registrada.');
}

const _solicitud = SolicitudRegistro(
  proyectoId: '1',
  unidadPrincipalId: '9',
  tipoVinculo: TipoVinculoRegistro.propietario,
  password: 'password123',
  personas: [
    PersonaRegistro(
      nombre: 'Principal Demo',
      rut: '12345678-5',
      email: 'principal@example.test',
      telefono: '+56911111111',
      telefonoEmergencia: '+56922222222',
      nombreEmergencia: 'Contacto',
    ),
  ],
  mascotas: [],
);

void main() {
  testWidgets(
    'al reabrir el asistente tras un registro exitoso parte en el primer paso',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final repository = _FakeRepository();
      final bloc = RegistroResidenteBloc(
        listarProyectosUseCase: ListarProyectosRegistroUseCase(repository),
        listarUnidadesUseCase: ListarUnidadesRegistroUseCase(repository),
        registrarUseCase: RegistrarSolicitudResidenteUseCase(repository),
      );
      addTearDown(bloc.close);

      // Simula el bloc global con un envío exitoso previo.
      bloc.add(const RegistroSolicitudEnviada(_solicitud));
      await tester.runAsync(
        () => bloc.stream.firstWhere((state) => state.enviado),
      );
      expect(bloc.state.enviado, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: BlocProvider.value(
            value: bloc,
            child: const RegistroWizardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(bloc.state.enviado, isFalse);
      expect(find.text('Elige tu condominio'), findsOneWidget);
      expect(find.text('Condominio Demo'), findsOneWidget);
      expect(find.text('Solicitud registrada.'), findsNothing);
    },
  );
}
