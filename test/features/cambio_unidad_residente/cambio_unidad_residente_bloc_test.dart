import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/entities/cambio_unidad_historial.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/entities/ocupante_vinculado.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/entities/residente_sin_unidad.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/entities/unidad_con_ocupantes.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/repositories/cambio_unidad_residente_repository.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/anexar_residente_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/liberar_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/listar_historial_cambio_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/listar_ocupantes_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/listar_residentes_sin_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/listar_unidades_cambio_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/mover_residente_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/presentation/bloc/cambio_unidad_residente_bloc.dart';

const _ocupante = OcupanteVinculado(
  vinculoId: 'vinculo-1',
  usuarioId: 'usuario-1',
  usuarioNombre: 'Ana Pérez',
  usuarioRut: '11111111-1',
  usuarioEmail: 'ana@example.test',
  unidadPrincipalId: 'unidad-1',
  unidad: '204',
  agrupacion: 'Torre A',
  tipoVinculo: 'residente',
  fechaInicio: '2026-01-01',
);

const _propietario = OcupanteVinculado(
  vinculoId: 'vinculo-2',
  usuarioId: 'usuario-2',
  usuarioNombre: 'Luis Pérez',
  unidadPrincipalId: 'unidad-1',
  unidad: '204',
  agrupacion: 'Torre A',
  tipoVinculo: 'propietario',
  fechaInicio: '2026-01-01',
);

const _unidadOcupada = UnidadConOcupantes(
  id: 'unidad-1',
  identificador: '204',
  agrupacion: 'Torre A',
  disponible: false,
  propietario: _propietario,
  ocupantes: [_ocupante],
);

const _unidadDisponible = UnidadConOcupantes(
  id: 'unidad-2',
  identificador: '305',
  agrupacion: 'Torre A',
  disponible: true,
  ocupantes: [],
);

const _historial = CambioUnidadHistorial(
  id: 'historial-1',
  usuario: 'Admin Demo',
  tipo: 'mover',
  resumen: 'Ana Pérez se movió de 204 a 305.',
  datos: {
    'residente': {'nombre': 'Ana Pérez'},
    'origen': {'identificador': '204'},
    'destino': {'identificador': '305'},
  },
);

const _residenteSinUnidad = ResidenteSinUnidad(
  usuarioId: 'usuario-3',
  nombre: 'Carla Demo',
  email: 'carla@example.test',
  rut: '33333333-3',
  rol: 'propietario',
);

class _FakeCambioUnidadRepository
    implements CambioUnidadResidenteRepository {
  List<OcupanteVinculado> ocupantesLista = const [_ocupante];
  List<UnidadConOcupantes> unidadesLista = const [
    _unidadOcupada,
    _unidadDisponible,
  ];

  List<CambioUnidadHistorial> historialLista = const [_historial];
  List<ResidenteSinUnidad> residentesLista = const [_residenteSinUnidad];

  bool fallaListado = false;
  bool fallaHistorial = false;
  bool fallaResidentes = false;
  bool fallaAnexo = false;
  int listarOcupantesLlamadas = 0;
  int listarUnidadesLlamadas = 0;
  int listarHistorialLlamadas = 0;
  String? emailBuscado;
  String? vinculoMovido;
  String? unidadDestino;
  String? unidadLiberada;
  String? anexoUsuarioId;
  String? anexoUnidadId;
  String? anexoTipo;

  @override
  Future<Either<Failure, List<OcupanteVinculado>>> listarOcupantes() async {
    listarOcupantesLlamadas++;
    if (fallaListado) {
      return const Left(ServerFailure('Sin conexión.'));
    }
    return Right(ocupantesLista);
  }

  @override
  Future<Either<Failure, List<UnidadConOcupantes>>> listarUnidades() async {
    listarUnidadesLlamadas++;
    if (fallaListado) {
      return const Left(ServerFailure('Sin conexión.'));
    }
    return Right(unidadesLista);
  }

  @override
  Future<Either<Failure, List<CambioUnidadHistorial>>> listarHistorial({
    String? tipo,
  }) async {
    listarHistorialLlamadas++;
    if (fallaHistorial) {
      return const Left(ServerFailure('Sin historial.'));
    }
    return Right(historialLista);
  }

  @override
  Future<Either<Failure, List<ResidenteSinUnidad>>> listarResidentesSinUnidad({
    required String email,
  }) async {
    emailBuscado = email;
    if (fallaResidentes) {
      return const Left(ServerFailure('Sin residentes.'));
    }
    return Right(residentesLista);
  }

  @override
  Future<Either<Failure, void>> anexar({
    required String usuarioId,
    required String unidadPrincipalId,
    required String tipoVinculo,
  }) async {
    anexoUsuarioId = usuarioId;
    anexoUnidadId = unidadPrincipalId;
    anexoTipo = tipoVinculo;
    if (fallaAnexo) {
      return const Left(ServerFailure('No se pudo anexar.'));
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> mover({
    required String vinculoId,
    required String unidadPrincipalId,
  }) async {
    vinculoMovido = vinculoId;
    unidadDestino = unidadPrincipalId;
    ocupantesLista = const [];
    unidadesLista = const [
      UnidadConOcupantes(
        id: 'unidad-1',
        identificador: '204',
        agrupacion: 'Torre A',
        disponible: true,
        ocupantes: [],
      ),
      UnidadConOcupantes(
        id: 'unidad-2',
        identificador: '305',
        agrupacion: 'Torre A',
        disponible: false,
        ocupantes: [_ocupante],
      ),
    ];
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> liberar({
    required String unidadPrincipalId,
  }) async {
    unidadLiberada = unidadPrincipalId;
    ocupantesLista = const [];
    unidadesLista = const [
      UnidadConOcupantes(
        id: 'unidad-1',
        identificador: '204',
        agrupacion: 'Torre A',
        disponible: true,
        ocupantes: [],
      ),
      _unidadDisponible,
    ];
    return const Right(null);
  }
}

CambioUnidadResidenteBloc _crearBloc(
  _FakeCambioUnidadRepository repository,
) {
  return CambioUnidadResidenteBloc(
    listarOcupantes: ListarOcupantesUseCase(repository),
    listarUnidades: ListarUnidadesCambioUnidadUseCase(repository),
    listarHistorial: ListarHistorialCambioUnidadUseCase(repository),
    listarResidentes: ListarResidentesSinUnidadUseCase(repository),
    mover: MoverResidenteUseCase(repository),
    liberar: LiberarUnidadUseCase(repository),
    anexar: AnexarResidenteUseCase(repository),
  );
}

void main() {
  late _FakeCambioUnidadRepository repository;
  late CambioUnidadResidenteBloc bloc;
  late List<CambioUnidadResidenteState> estados;

  setUp(() {
    repository = _FakeCambioUnidadRepository();
    bloc = _crearBloc(repository);
    estados = [];
    bloc.stream.listen(estados.add);
  });

  tearDown(() async {
    await bloc.close();
  });

  test('carga ocupantes y unidades del proyecto', () async {
    bloc.add(const CambioUnidadIniciado());
    await pumpEventQueue();

    expect(estados.last.status, CambioUnidadResidenteStatus.cargado);
    expect(estados.last.ocupantes, repository.ocupantesLista);
    expect(estados.last.unidades, repository.unidadesLista);
    expect(estados.last.unidadesDisponibles, [_unidadDisponible]);
    expect(estados.last.unidadesConOcupantes, [_unidadOcupada]);
  });

  test('unidadesVacias excluye unidades con propietario sin ocupantes', () {
    const state = CambioUnidadResidenteState(
      unidades: [
        UnidadConOcupantes(
          id: 'unidad-3',
          identificador: '400',
          agrupacion: 'Torre A',
          disponible: true,
          propietario: _propietario,
          ocupantes: [],
        ),
        _unidadDisponible,
      ],
    );

    expect(state.unidadesVacias, const [_unidadDisponible]);
  });

  test('cambia entre las secciones mover y liberar', () async {
    bloc.add(const CambioUnidadIniciado());
    await pumpEventQueue();

    bloc.add(
      const SeccionCambioUnidadCambiada(SeccionCambioUnidad.liberar),
    );
    await pumpEventQueue();

    expect(estados.last.seccion, SeccionCambioUnidad.liberar);
  });

  test('mueve un residente y recarga los listados', () async {
    bloc.add(const CambioUnidadIniciado());
    await pumpEventQueue();

    bloc.add(
      const ResidenteMovido(
        vinculoId: 'vinculo-1',
        unidadPrincipalId: 'unidad-2',
      ),
    );
    await pumpEventQueue();

    expect(repository.vinculoMovido, 'vinculo-1');
    expect(repository.unidadDestino, 'unidad-2');
    expect(estados.last.status, CambioUnidadResidenteStatus.cargado);
    expect(estados.last.mensaje, 'Residente movido de unidad.');
    expect(estados.last.ocupantes, isEmpty);
  });

  test('libera una unidad y recarga los listados', () async {
    bloc.add(const CambioUnidadIniciado());
    await pumpEventQueue();

    bloc.add(const UnidadLiberada('unidad-1'));
    await pumpEventQueue();

    expect(repository.unidadLiberada, 'unidad-1');
    expect(estados.last.mensaje, 'Unidad liberada.');
    expect(estados.last.unidadesConOcupantes, isEmpty);
  });

  test('expone error de carga', () async {
    repository.fallaListado = true;

    bloc.add(const CambioUnidadIniciado());
    await pumpEventQueue();

    expect(estados.last.status, CambioUnidadResidenteStatus.error);
    expect(estados.last.mensaje, 'Sin conexión.');
  });

  test('carga el historial de cambios', () async {
    bloc.add(const HistorialCambiosSolicitado());
    await pumpEventQueue();

    expect(repository.listarHistorialLlamadas, 1);
    expect(estados.last.cargandoHistorial, isFalse);
    expect(estados.last.historialCargado, isTrue);
    expect(estados.last.historial, [_historial]);
    expect(estados.last.errorHistorial, isNull);
  });

  test('expone error de historial sin ocultar la sección', () async {
    repository.fallaHistorial = true;

    bloc.add(const HistorialCambiosSolicitado());
    await pumpEventQueue();

    expect(estados.last.historialCargado, isFalse);
    expect(estados.last.cargandoHistorial, isFalse);
    expect(estados.last.errorHistorial, 'Sin historial.');
  });

  test('mover invalida el historial cargado', () async {
    bloc.add(const CambioUnidadIniciado());
    bloc.add(const HistorialCambiosSolicitado());
    await pumpEventQueue();

    expect(estados.last.historial, isNotEmpty);

    bloc.add(
      const ResidenteMovido(
        vinculoId: 'vinculo-1',
        unidadPrincipalId: 'unidad-2',
      ),
    );
    await pumpEventQueue();

    expect(estados.last.historialCargado, isFalse);
    expect(estados.last.historial, isEmpty);
  });

  test('busca residentes sin unidad por correo', () async {
    bloc.add(const ResidentesSinUnidadSolicitados('carla'));
    await pumpEventQueue();

    expect(repository.emailBuscado, 'carla');
    expect(estados.last.residentesSinUnidad, const [_residenteSinUnidad]);
    expect(estados.last.cargandoResidentes, isFalse);
  });

  test('no consulta residentes con menos de tres caracteres', () async {
    bloc.add(const ResidentesSinUnidadSolicitados('ca'));
    await pumpEventQueue();

    expect(repository.emailBuscado, isNull);
    expect(estados.last.residentesSinUnidad, isEmpty);
  });

  test('anexa residente y refresca la busqueda', () async {
    bloc.add(const CambioUnidadIniciado());
    bloc.add(const ResidentesSinUnidadSolicitados('carla'));
    await pumpEventQueue();

    bloc.add(
      const AnexarResidenteSolicitado(
        usuarioId: 'usuario-3',
        unidadPrincipalId: 'unidad-2',
        tipoVinculo: 'propietario',
      ),
    );
    await pumpEventQueue();

    expect(repository.anexoUsuarioId, 'usuario-3');
    expect(repository.anexoUnidadId, 'unidad-2');
    expect(repository.anexoTipo, 'propietario');
    expect(estados.last.mensaje, 'Residente anexado a la unidad.');
    expect(estados.last.anexosCompletados, 1);
    expect(repository.emailBuscado, 'carla');
  });

  test('expone error al anexar sin marcar el anexo como completado', () async {
    repository.fallaAnexo = true;

    bloc.add(
      const AnexarResidenteSolicitado(
        usuarioId: 'usuario-3',
        unidadPrincipalId: 'unidad-2',
        tipoVinculo: 'arrendatario',
      ),
    );
    await pumpEventQueue();

    expect(estados.last.mensaje, 'No se pudo anexar.');
    expect(estados.last.anexosCompletados, 0);
  });
}
