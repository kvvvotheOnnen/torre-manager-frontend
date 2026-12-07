import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/entities/acceso.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/entities/configuracion_control_acceso.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/entities/estacionamiento.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/entities/estado_visita.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/entities/unidad_con_ocupantes.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/entities/unidad_disponible.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/entities/visita.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/repositories/control_acceso_repository.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/actualizar_configuracion_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/cancelar_visita_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/crear_visita_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/listar_bitacora_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/listar_estacionamientos_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/listar_mis_unidades_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/listar_mis_visitas_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/listar_unidades_control_acceso_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/listar_visitas_esperadas_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/listar_visitas_pasadas_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/obtener_configuracion_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/registrar_acceso_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/usecases/registrar_salida_usecase.dart';
import 'package:torre_manager_frontend/features/control_acceso/presentation/bloc/control_acceso_bloc.dart';

Visita _visita({
  String id = 'visita-1',
  String nombre = 'Visitante de prueba',
  EstadoVisita estado = EstadoVisita.autorizada,
}) {
  return Visita(
    id: id,
    proyectoId: 'proyecto-1',
    unidadPrincipalId: 'unidad-1',
    unidadIdentificador: 'Unidad 801',
    usuarioId: 'usuario-1',
    usuarioNombre: 'Ana Pérez',
    origen: 'residente',
    nombreVisitante: nombre,
    documento: null,
    telefono: null,
    cantidadPersonas: 2,
    fecha: DateTime(2026, 12, 1),
    horaDesde: '18:00',
    horaHasta: '21:00',
    requiereEstacionamiento: false,
    patente: null,
    notas: null,
    estado: estado,
    estadoEtiqueta: estado.etiqueta,
    esPropia: true,
    puedeCancelar: estado == EstadoVisita.autorizada,
    creadoEn: null,
  );
}

Acceso _acceso({String id = 'acceso-1'}) {
  return Acceso(
    id: id,
    proyectoId: 'proyecto-1',
    visitaId: 'visita-1',
    unidadPrincipalId: 'unidad-1',
    unidadIdentificador: 'Unidad 801',
    usuarioResidenteId: null,
    tipoPersona: 'visita',
    tipoPersonaEtiqueta: 'Visita',
    nombre: 'Visitante de prueba',
    documento: null,
    tipoMovimiento: 'entrada',
    registroEntradaId: null,
    ocurridoAt: DateTime(2026, 12, 1, 18),
    registradoPorNombre: 'Conserje',
    observaciones: null,
    salidaEn: null,
    estaDentro: true,
    vehiculo: null,
    creadoEn: null,
  );
}

Estacionamiento _estacionamiento() {
  return const Estacionamiento(
    id: 'spot-1',
    unidadPrincipalId: null,
    identificador: 'V-01',
    asignacion: 'visita',
    ocupado: false,
    disponible: true,
    patente: null,
    entradaEn: null,
    vigenciaHasta: null,
    vencido: false,
  );
}

class _FakeControlAccesoRepository implements ControlAccesoRepositoryInterface {
  List<Visita> misVisitasLista = [_visita()];
  List<Visita> esperadasLista = [_visita(id: 'visita-2')];
  List<Visita> pasadasLista = [
    _visita(id: 'visita-pasada-1', estado: EstadoVisita.finalizada),
  ];
  List<UnidadDisponible> misUnidadesLista = const [
    UnidadDisponible(
      id: 'unidad-1',
      identificador: 'Unidad 801',
      agrupacion: 'Torre A',
    ),
  ];
  List<UnidadConOcupantes> unidadesLista = const [];
  List<Acceso> accesosLista = [_acceso()];
  List<Estacionamiento> estacionamientosLista = [_estacionamiento()];
  ConfiguracionControlAcceso configuracion = const ConfiguracionControlAcceso(
    horaLimiteEstacionamientoVisita: '22:00',
    minutosTolerancia: 15,
    zonaHoraria: 'America/Santiago',
  );

  int crearLlamadas = 0;

  @override
  Future<Either<Failure, List<Visita>>> listarMisVisitas() async {
    return Right(misVisitasLista);
  }

  @override
  Future<Either<Failure, Visita>> crearVisita({
    required String unidadPrincipalId,
    required String nombreVisitante,
    String? documento,
    String? telefono,
    required int cantidadPersonas,
    required DateTime fecha,
    required String horaDesde,
    required String horaHasta,
    required bool requiereEstacionamiento,
    String? patente,
    String? notas,
  }) async {
    crearLlamadas++;
    final nueva = _visita(id: 'visita-nueva', nombre: nombreVisitante);
    misVisitasLista = [nueva, ...misVisitasLista];
    return Right(nueva);
  }

  @override
  Future<Either<Failure, Visita>> cancelarVisita(String id) async {
    return Right(_visita(id: id, estado: EstadoVisita.cancelada));
  }

  @override
  Future<Either<Failure, List<UnidadDisponible>>> listarMisUnidades() async {
    return Right(misUnidadesLista);
  }

  @override
  Future<Either<Failure, List<Visita>>> listarVisitasEsperadas() async {
    return Right(esperadasLista);
  }

  @override
  Future<Either<Failure, List<Visita>>> listarVisitasPasadas() async {
    return Right(pasadasLista);
  }

  @override
  Future<Either<Failure, List<UnidadConOcupantes>>> listarUnidades() async {
    return Right(unidadesLista);
  }

  @override
  Future<Either<Failure, List<Acceso>>> listarBitacora({
    String? fecha,
    String? tipoPersona,
    bool? soloAbiertos,
  }) async {
    return Right(accesosLista);
  }

  @override
  Future<Either<Failure, List<Estacionamiento>>> listarEstacionamientos() async {
    return Right(estacionamientosLista);
  }

  @override
  Future<Either<Failure, Acceso>> registrarAcceso({
    required String tipoPersona,
    String? visitaId,
    String? unidadPrincipalId,
    String? usuarioResidenteId,
    required String nombre,
    String? documento,
    String? patente,
    required bool usarEstacionamiento,
    String? estacionamientoId,
    String? observaciones,
  }) async {
    return Right(_acceso(id: 'acceso-nuevo'));
  }

  @override
  Future<Either<Failure, Acceso>> registrarSalida({
    required String id,
    required bool cerrarVehiculo,
  }) async {
    return Right(_acceso(id: id));
  }

  @override
  Future<Either<Failure, ConfiguracionControlAcceso>> obtenerConfiguracion() async {
    return Right(configuracion);
  }

  @override
  Future<Either<Failure, ConfiguracionControlAcceso>> actualizarConfiguracion({
    required String horaLimite,
    required int minutosTolerancia,
  }) async {
    configuracion = ConfiguracionControlAcceso(
      horaLimiteEstacionamientoVisita: horaLimite,
      minutosTolerancia: minutosTolerancia,
      zonaHoraria: 'America/Santiago',
    );
    return Right(configuracion);
  }
}

ControlAccesoBloc _crearBloc(_FakeControlAccesoRepository repositorio) {
  return ControlAccesoBloc(
    listarMisVisitas: ListarMisVisitasUseCase(repositorio),
    crearVisita: CrearVisitaUseCase(repositorio),
    cancelarVisita: CancelarVisitaUseCase(repositorio),
    listarMisUnidades: ListarMisUnidadesUseCase(repositorio),
    listarVisitasEsperadas: ListarVisitasEsperadasUseCase(repositorio),
    listarVisitasPasadas: ListarVisitasPasadasUseCase(repositorio),
    listarUnidades: ListarUnidadesControlAccesoUseCase(repositorio),
    listarBitacora: ListarBitacoraUseCase(repositorio),
    listarEstacionamientos: ListarEstacionamientosUseCase(repositorio),
    registrarAcceso: RegistrarAccesoUseCase(repositorio),
    registrarSalida: RegistrarSalidaUseCase(repositorio),
    obtenerConfiguracion: ObtenerConfiguracionUseCase(repositorio),
    actualizarConfiguracion: ActualizarConfiguracionUseCase(repositorio),
  );
}

void main() {
  test('carga visitas propias y datos de gestión al iniciar', () async {
    final repositorio = _FakeControlAccesoRepository();
    final bloc = _crearBloc(repositorio);

    bloc.add(
      const ControlAccesoIniciado(
        puedeMisVisitas: true,
        puedeBitacora: true,
        puedeRegistrar: true,
        puedeConfigurar: true,
      ),
    );

    final estado = await bloc.stream.firstWhere(
      (state) => state.status == ControlAccesoStatus.cargado,
    );

    expect(estado.misVisitas, hasLength(1));
    expect(estado.visitasEsperadas, hasLength(1));
    expect(estado.visitasPasadas, hasLength(1));
    expect(estado.visitasPasadas.first.estado, EstadoVisita.finalizada);
    expect(estado.accesos, hasLength(1));
    expect(estado.estacionamientos, hasLength(1));
    expect(estado.configuracion?.horaLimiteEstacionamientoVisita, '22:00');
    expect(estado.misUnidades.first.etiqueta, 'Torre A · Unidad 801');
    await bloc.close();
  });

  test('crear una visita la agrega al estado y notifica', () async {
    final repositorio = _FakeControlAccesoRepository();
    final bloc = _crearBloc(repositorio);
    bloc.add(
      const ControlAccesoIniciado(
        puedeMisVisitas: true,
        puedeBitacora: false,
        puedeRegistrar: false,
        puedeConfigurar: false,
      ),
    );
    await bloc.stream.firstWhere(
      (state) => state.status == ControlAccesoStatus.cargado,
    );

    bloc.add(
      VisitaCreadaSolicitada(
        unidadPrincipalId: 'unidad-1',
        nombreVisitante: 'Nueva visita',
        documento: null,
        telefono: null,
        cantidadPersonas: 2,
        fecha: DateTime(2026, 12, 2),
        horaDesde: '10:00',
        horaHasta: '12:00',
        requiereEstacionamiento: false,
        patente: null,
        notas: null,
      ),
    );

    final estado = await bloc.stream.firstWhere(
      (state) => state.mensaje == 'Visita registrada.',
    );

    expect(repositorio.crearLlamadas, 1);
    expect(estado.misVisitas.any((v) => v.id == 'visita-nueva'), isTrue);
    expect(estado.procesando, isFalse);
    await bloc.close();
  });
}
