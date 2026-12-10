import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/registro_residente/domain/entities/registro_residente.dart';
import 'package:torre_manager_frontend/features/solicitar_unidad/domain/entities/solicitud_unidad.dart';
import 'package:torre_manager_frontend/features/solicitar_unidad/domain/repositories/solicitar_unidad_repository.dart';
import 'package:torre_manager_frontend/features/solicitar_unidad/domain/usecases/enviar_solicitud_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/solicitar_unidad/domain/usecases/listar_proyectos_solicitud_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/solicitar_unidad/domain/usecases/listar_unidades_disponibles_usecase.dart';
import 'package:torre_manager_frontend/features/solicitar_unidad/presentation/bloc/solicitar_unidad_bloc.dart';

const _proyecto = ProyectoRegistro(id: '2', nombre: 'Proyecto Beta');
const _libre = UnidadRegistro(
  id: '20',
  identificador: '201',
  agrupacion: 'Torre B',
  etiqueta: 'Torre B - 201',
);
const _conDueno = UnidadRegistro(
  id: '21',
  identificador: '202',
  agrupacion: 'Torre B',
  etiqueta: 'Torre B - 202',
);

class _FakeRepository implements SolicitarUnidadRepository {
  _FakeRepository({this.fallaEnvio = false});

  final bool fallaEnvio;
  final List<TipoVinculoRegistro> tiposConsultados = [];
  SolicitudUnidad? enviada;

  @override
  Future<Either<Failure, List<ProyectoRegistro>>> listarProyectos() async =>
      const Right([_proyecto]);

  @override
  Future<Either<Failure, List<UnidadRegistro>>> listarUnidadesDisponibles(
    String proyectoId,
    TipoVinculoRegistro tipo,
  ) async {
    tiposConsultados.add(tipo);
    // Para arriendo, una unidad con dueño pero sin ocupante sí está disponible.
    return Right(
      tipo == TipoVinculoRegistro.propietario
          ? const [_libre]
          : const [_libre, _conDueno],
    );
  }

  @override
  Future<Either<Failure, String>> solicitar(SolicitudUnidad solicitud) async {
    enviada = solicitud;
    return fallaEnvio
        ? const Left(ServerFailure('Ya tienes una solicitud pendiente.'))
        : const Right('Solicitud enviada.');
  }
}

SolicitarUnidadBloc _crearBloc(SolicitarUnidadRepository repository) {
  return SolicitarUnidadBloc(
    listarProyectosUseCase: ListarProyectosSolicitudUnidadUseCase(repository),
    listarUnidadesUseCase: ListarUnidadesDisponiblesUseCase(repository),
    enviarUseCase: EnviarSolicitudUnidadUseCase(repository),
  );
}

Future<void> _esperar(
  SolicitarUnidadBloc bloc,
  bool Function(SolicitarUnidadState) cond,
) => bloc.stream.firstWhere(cond);

void main() {
  test('carga proyectos y unidades disponibles según el tipo', () async {
    final repo = _FakeRepository();
    final bloc = _crearBloc(repo);

    bloc.add(const SolicitarUnidadIniciada());
    await _esperar(bloc, (s) => !s.cargandoProyectos && s.proyectos.isNotEmpty);

    bloc.add(const SolicitarUnidadProyectoCambiado(_proyecto));
    await _esperar(bloc, (s) => !s.cargandoUnidades && s.unidades.isNotEmpty);
    expect(bloc.state.unidades, [_libre]);

    bloc.add(const SolicitarUnidadUnidadCambiada(_libre));
    await _esperar(bloc, (s) => s.unidad == _libre);

    bloc.add(
      const SolicitarUnidadTipoCambiado(TipoVinculoRegistro.arrendatario),
    );
    await _esperar(bloc, (s) => !s.cargandoUnidades && s.unidades.length == 2);

    expect(
      bloc.state.unidad,
      isNull,
      reason: 'cambiar el tipo limpia la unidad',
    );
    expect(repo.tiposConsultados, [
      TipoVinculoRegistro.propietario,
      TipoVinculoRegistro.arrendatario,
    ]);
    await bloc.close();
  });

  test('envía la solicitud con proyecto, unidad y tipo', () async {
    final repo = _FakeRepository();
    final bloc = _crearBloc(repo);

    bloc.add(const SolicitarUnidadProyectoCambiado(_proyecto));
    await _esperar(bloc, (s) => s.unidades.isNotEmpty);
    bloc.add(const SolicitarUnidadUnidadCambiada(_libre));
    await _esperar(bloc, (s) => s.puedeEnviar);

    bloc.add(const SolicitarUnidadEnviada());
    await _esperar(bloc, (s) => s.enviado);

    expect(
      repo.enviada,
      const SolicitudUnidad(
        proyectoId: '2',
        unidadPrincipalId: '20',
        tipoVinculo: TipoVinculoRegistro.propietario,
      ),
    );
    expect(bloc.state.mensajeExito, 'Solicitud enviada.');
    await bloc.close();
  });

  test('muestra el error del servidor y permite reintentar', () async {
    final bloc = _crearBloc(_FakeRepository(fallaEnvio: true));

    bloc.add(const SolicitarUnidadProyectoCambiado(_proyecto));
    await _esperar(bloc, (s) => s.unidades.isNotEmpty);
    bloc.add(const SolicitarUnidadUnidadCambiada(_libre));
    await _esperar(bloc, (s) => s.puedeEnviar);

    bloc.add(const SolicitarUnidadEnviada());
    await _esperar(bloc, (s) => s.error != null);

    expect(bloc.state.enviado, isFalse);
    expect(bloc.state.puedeEnviar, isTrue);
    await bloc.close();
  });
}
