import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/conserjes/domain/entities/conserje.dart';
import 'package:torre_manager_frontend/features/conserjes/domain/repositories/conserjes_repository.dart';
import 'package:torre_manager_frontend/features/conserjes/domain/usecases/cambiar_estado_conserje_usecase.dart';
import 'package:torre_manager_frontend/features/conserjes/domain/usecases/crear_conserje_usecase.dart';
import 'package:torre_manager_frontend/features/conserjes/domain/usecases/listar_conserjes_usecase.dart';
import 'package:torre_manager_frontend/features/conserjes/domain/usecases/vincular_conserje_usecase.dart';
import 'package:torre_manager_frontend/features/conserjes/presentation/bloc/conserjes_bloc.dart';

const _conserje = Conserje(
  id: '1',
  nombre: 'Conserje Uno',
  correo: 'conserje1@example.test',
  rut: '12345678-5',
  estado: 'activo',
);

class _FakeConserjesRepository implements ConserjesRepositoryInterface {
  _FakeConserjesRepository(this._resultado);

  Either<Failure, List<Conserje>> _resultado;
  List<Conserje> conserjes = [_conserje];
  String? creadoEmail;
  String? vinculadoEmail;
  String? estadoSolicitado;

  @override
  Future<Either<Failure, List<Conserje>>> listar() async {
    return _resultado;
  }

  @override
  Future<Either<Failure, Conserje>> crear({
    required String nombre,
    required String email,
    required String password,
    required String rut,
  }) async {
    creadoEmail = email;
    final nuevo = Conserje(
      id: '2',
      nombre: nombre,
      correo: email,
      rut: rut,
      estado: 'activo',
    );
    conserjes = [...conserjes, nuevo];
    _resultado = Right(conserjes);
    return Right(nuevo);
  }

  @override
  Future<Either<Failure, Conserje>> vincular(String email) async {
    vinculadoEmail = email;
    return const Right(_conserje);
  }

  @override
  Future<Either<Failure, Conserje>> cambiarEstado({
    required String id,
    required String estado,
  }) async {
    estadoSolicitado = estado;
    final actualizado = _conserje.copyWith(estado: estado);
    conserjes = [_conserje.copyWith(estado: estado)];
    _resultado = Right(conserjes);
    return Right(actualizado);
  }
}

ConserjesBloc _bloc(_FakeConserjesRepository repository) {
  return ConserjesBloc(
    listarConserjes: ListarConserjesUseCase(repository),
    crearConserje: CrearConserjeUseCase(repository),
    vincularConserje: VincularConserjeUseCase(repository),
    cambiarEstadoConserje: CambiarEstadoConserjeUseCase(repository),
  );
}

void main() {
  test('carga los conserjes del proyecto', () async {
    final repositorio = _FakeConserjesRepository(const Right([_conserje]));
    final bloc = _bloc(repositorio);
    final estados = <ConserjesState>[];
    final suscripcion = bloc.stream.listen(estados.add);

    bloc.add(const ConserjesSolicitados());
    await pumpEventQueue();

    expect(estados.first.status, ConserjesStatus.cargando);
    expect(estados.last.status, ConserjesStatus.cargado);
    expect(estados.last.conserjes, [_conserje]);

    await suscripcion.cancel();
    await bloc.close();
  });

  test('crea un conserje y recarga el listado', () async {
    final repositorio = _FakeConserjesRepository(const Right([_conserje]));
    final bloc = _bloc(repositorio);
    final estados = <ConserjesState>[];
    final suscripcion = bloc.stream.listen(estados.add);

    bloc.add(const ConserjesSolicitados());
    await pumpEventQueue();

    bloc.add(
      const ConserjeCreadoSolicitado(
        nombre: 'Conserje Dos',
        email: 'conserje2@example.test',
        password: 'password123',
        rut: '11111111-1',
      ),
    );
    await pumpEventQueue();

    expect(repositorio.creadoEmail, 'conserje2@example.test');
    expect(estados.last.conserjes, hasLength(2));
    expect(estados.last.mensaje, contains('registrado'));

    await suscripcion.cancel();
    await bloc.close();
  });

  test('vincula un conserje existente', () async {
    final repositorio = _FakeConserjesRepository(const Right([_conserje]));
    final bloc = _bloc(repositorio);
    final estados = <ConserjesState>[];
    final suscripcion = bloc.stream.listen(estados.add);

    bloc.add(const ConserjeVinculadoSolicitado('conserje1@example.test'));
    await pumpEventQueue();

    expect(repositorio.vinculadoEmail, 'conserje1@example.test');
    expect(estados.last.mensaje, contains('vinculado'));

    await suscripcion.cancel();
    await bloc.close();
  });

  test('cambia el estado del conserje en el listado', () async {
    final repositorio = _FakeConserjesRepository(const Right([_conserje]));
    final bloc = _bloc(repositorio);
    final estados = <ConserjesState>[];
    final suscripcion = bloc.stream.listen(estados.add);

    bloc.add(const ConserjesSolicitados());
    await pumpEventQueue();

    bloc.add(
      const ConserjeEstadoCambiadoSolicitado(id: '1', estado: 'inactivo'),
    );
    await pumpEventQueue();

    expect(repositorio.estadoSolicitado, 'inactivo');
    expect(estados.last.conserjes.single.estaActivo, isFalse);
    expect(estados.last.mensaje, contains('desactivado'));

    await suscripcion.cancel();
    await bloc.close();
  });

  test('expone el error de carga', () async {
    final repositorio = _FakeConserjesRepository(
      const Left(ServerFailure('Sin conexión.')),
    );
    final bloc = _bloc(repositorio);
    final estados = <ConserjesState>[];
    final suscripcion = bloc.stream.listen(estados.add);

    bloc.add(const ConserjesSolicitados());
    await pumpEventQueue();

    expect(estados.last.status, ConserjesStatus.error);
    expect(estados.last.mensaje, 'Sin conexión.');

    await suscripcion.cancel();
    await bloc.close();
  });
}
