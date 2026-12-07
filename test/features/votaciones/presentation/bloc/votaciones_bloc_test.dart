import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/entities/estado_votacion.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/entities/opcion_votacion.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/entities/resultado_votacion.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/entities/votacion.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/repositories/votaciones_repository.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/usecases/crear_votacion_usecase.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/usecases/emitir_voto_usecase.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/usecases/listar_votaciones_usecase.dart';
import 'package:torre_manager_frontend/features/votaciones/presentation/bloc/votaciones_bloc.dart';

const _opciones = [
  OpcionVotacion(id: '1', etiqueta: 'Apruebo', orden: 1),
  OpcionVotacion(id: '2', etiqueta: 'Rechazo', orden: 2),
];

Votacion _votacion({
  String id = '1',
  EstadoVotacion estado = EstadoVotacion.activa,
  int totalVotos = 0,
  bool puedeVotar = true,
  bool yaVoto = false,
  String? miOpcionId,
  List<ResultadoVotacion>? resultados,
}) {
  return Votacion(
    id: id,
    titulo: 'Votación $id',
    descripcion: 'Descripción',
    fechaInicio: DateTime(2026, 12, 7),
    fechaFin: DateTime(2026, 12, 14),
    estado: estado,
    opciones: _opciones,
    totalVotos: totalVotos,
    puedeVotar: puedeVotar,
    yaVoto: yaVoto,
    miOpcionId: miOpcionId,
    resultados: resultados,
    creadoEn: DateTime(2026, 12, 7),
  );
}

class _FakeVotacionesRepository implements VotacionesRepositoryInterface {
  List<Votacion> votaciones = [];
  Failure? listarFailure;
  Failure? votarFailure;
  Votacion? votacionVotada;
  int crearLlamadas = 0;

  @override
  Future<Either<Failure, List<Votacion>>> listar({
    required String filtro,
  }) async {
    if (listarFailure != null) return Left(listarFailure!);
    return Right(List.of(votaciones));
  }

  @override
  Future<Either<Failure, Votacion>> crear({
    required String titulo,
    required String descripcion,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required List<String> opciones,
  }) async {
    crearLlamadas++;
    final nueva = _votacion(id: 'nueva');
    votaciones = [...votaciones, nueva];
    return Right(nueva);
  }

  @override
  Future<Either<Failure, Votacion>> votar({
    required String votacionId,
    required String opcionId,
  }) async {
    if (votarFailure != null) return Left(votarFailure!);
    return Right(votacionVotada!);
  }
}

VotacionesBloc _bloc(_FakeVotacionesRepository repository) {
  return VotacionesBloc(
    listar: ListarVotacionesUseCase(repository),
    crear: CrearVotacionUseCase(repository),
    votar: EmitirVotoUseCase(repository),
  );
}

void main() {
  test('lista las votaciones del filtro', () async {
    final repository = _FakeVotacionesRepository()..votaciones = [_votacion()];
    final bloc = _bloc(repository);

    final states = <VotacionesState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const VotacionesSolicitadas(filtro: 'activas'));

    await pumpEventQueue();
    await subscription.cancel();
    await bloc.close();

    expect(states.first.status, VotacionesStatus.cargando);
    expect(states.last.status, VotacionesStatus.cargado);
    expect(states.last.filtro, 'activas');
    expect(states.last.votaciones.length, 1);
  });

  test('emite error cuando falla el listado', () async {
    final repository = _FakeVotacionesRepository()
      ..listarFailure = const ServerFailure('Sin conexión');
    final bloc = _bloc(repository);

    final states = <VotacionesState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const VotacionesSolicitadas(filtro: 'activas'));

    await pumpEventQueue();
    await subscription.cancel();
    await bloc.close();

    expect(states.last.status, VotacionesStatus.error);
    expect(states.last.mensaje, 'Sin conexión');
  });

  test('actualiza la votación al emitir un voto', () async {
    final repository = _FakeVotacionesRepository()
      ..votaciones = [_votacion()]
      ..votacionVotada = _votacion(
        totalVotos: 1,
        puedeVotar: false,
        yaVoto: true,
        miOpcionId: '1',
      );
    final bloc = _bloc(repository);

    bloc.add(const VotacionesSolicitadas(filtro: 'activas'));
    await pumpEventQueue();

    final states = <VotacionesState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const VotoEmitido(votacionId: '1', opcionId: '1'));
    await pumpEventQueue();

    await subscription.cancel();
    await bloc.close();

    expect(states.last.status, VotacionesStatus.cargado);
    expect(states.last.votaciones.single.yaVoto, isTrue);
    expect(states.last.votaciones.single.totalVotos, 1);
  });

  test('crea una votación y refresca el listado', () async {
    final repository = _FakeVotacionesRepository();
    final bloc = _bloc(repository);

    bloc.add(const VotacionesSolicitadas(filtro: 'todas'));
    await pumpEventQueue();

    final states = <VotacionesState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(
      VotacionCreada(
        titulo: 'Nueva',
        descripcion: 'Descripción',
        fechaInicio: DateTime(2026, 12, 7),
        fechaFin: DateTime(2026, 12, 14),
        opciones: const ['Apruebo', 'Rechazo'],
      ),
    );

    await pumpEventQueue();
    await subscription.cancel();
    await bloc.close();

    expect(repository.crearLlamadas, 1);
    expect(states.last.status, VotacionesStatus.cargado);
    expect(states.last.votaciones.length, 1);
  });
}
