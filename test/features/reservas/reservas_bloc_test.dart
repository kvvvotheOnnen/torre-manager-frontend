import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/bloqueo_reserva.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/espacio_reservable.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/estado_dia.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/pago_reserva_iniciado.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/reserva.dart';
import 'package:torre_manager_frontend/features/reservas/domain/repositories/reservas_repository.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/actualizar_precio_referencia_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/aprobar_reserva_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/bloquear_dia_reserva_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/cancelar_reserva_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/crear_reserva_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/desbloquear_dia_reserva_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/iniciar_pago_reserva_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/listar_bloqueos_reserva_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/listar_espacios_reservables_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/listar_mis_reservas_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/listar_reservas_gestion_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/listar_unidades_reservables_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/obtener_calendario_espacio_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/obtener_terminos_reserva_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/rechazar_reserva_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/presentation/bloc/reservas_bloc.dart';

const _quincho = EspacioReservable(
  id: '1',
  nombre: 'Quincho',
  descripcion: 'Quincho del edificio.',
  capacidad: 25,
  precioReferencia: 25000,
  requiereAprobacion: true,
  diasAnticipacion: 30,
  imagen: null,
  atributos: {},
);

const _piscina = EspacioReservable(
  id: '2',
  nombre: 'Piscina',
  descripcion: 'Piscina del condominio.',
  capacidad: 30,
  precioReferencia: 0,
  requiereAprobacion: true,
  diasAnticipacion: 15,
  imagen: null,
  atributos: {},
);

Reserva _reserva({
  String id = '1',
  String espacioId = '1',
  EstadoReserva estado = EstadoReserva.pendiente,
  bool esPropia = true,
  bool puedeCancelar = true,
  String? motivoRechazo,
  DateTime? creadoEn,
  EstadoPagoReserva? estadoPago,
  bool puedePagar = false,
}) {
  return Reserva(
    id: id,
    proyectoId: 'proyecto-1',
    espacioId: espacioId,
    espacioNombre: 'Quincho',
    unidadPrincipalId: 'unidad-1',
    unidadIdentificador: 'Unidad 801',
    usuarioId: 'usuario-1',
    solicitanteNombre: 'Ana Pérez',
    fecha: DateTime(2026, 12, 15),
    cantidadPersonas: 4,
    motivo: 'Cumpleaños familiar',
    nombreResponsable: 'Ana Pérez',
    estado: estado,
    estadoEtiqueta: estado.etiqueta,
    monto: null,
    estadoPago: estadoPago,
    estadoPagoEtiqueta: estadoPago?.etiqueta,
    pagoExpiraEn: null,
    pagadoEn: null,
    precioReferencia: null,
    motivoRechazo: motivoRechazo,
    decididoPorNombre: null,
    decididoEn: null,
    creadoEn: creadoEn,
    esPropia: esPropia,
    puedeCancelar: puedeCancelar,
    puedePagar: puedePagar,
  );
}

class _FakeReservasRepository implements ReservasRepositoryInterface {
  List<EspacioReservable> espacios = const [_quincho];
  List<Reserva> misReservasLista = [];
  List<Reserva> gestionLista = [];
  List<BloqueoReserva> bloqueosLista = [];
  List<UnidadReservable> unidadesLista = const [
    UnidadReservable(id: 'unidad-1', identificador: 'Unidad 801'),
  ];
  TerminosReserva terminos = const TerminosReserva(
    version: '2026-12-01',
    texto: 'Términos de prueba.',
  );

  bool fallaEspacios = false;
  int espaciosLlamados = 0;
  int misReservasLlamadas = 0;
  int unidadesLlamadas = 0;
  int terminosLlamados = 0;
  int gestionLlamadas = 0;
  int calendarioLlamadas = 0;
  int crearLlamadas = 0;
  String? aprobadaId;
  int? aprobadaMonto;
  String? rechazadaId;
  String? motivoRechazo;
  String? canceladaId;
  String? bloqueadaFecha;
  String? desbloqueadaId;

  @override
  Future<Either<Failure, List<EspacioReservable>>> listarEspacios() async {
    espaciosLlamados++;
    if (fallaEspacios) {
      return const Left(ServerFailure('Sin conexión.'));
    }
    return Right(espacios);
  }

  @override
  Future<Either<Failure, CalendarioEspacio>> obtenerCalendario({
    required String espacioId,
    required int anio,
    required int mes,
  }) async {
    calendarioLlamadas++;
    final espacio = espacios.firstWhere((item) => item.id == espacioId);
    return Right(
      CalendarioEspacio(
        espacio: espacio,
        anio: anio,
        mes: mes,
        dias: [
          DiaCalendario(
            fecha: DateTime(anio, mes, 15),
            estado: EstadoDia.pendiente,
            esPropia: true,
            reserva: _reserva(espacioId: espacioId),
          ),
        ],
      ),
    );
  }

  @override
  Future<Either<Failure, List<UnidadReservable>>> listarUnidades() async {
    unidadesLlamadas++;
    return Right(unidadesLista);
  }

  @override
  Future<Either<Failure, TerminosReserva>> obtenerTerminos() async {
    terminosLlamados++;
    return Right(terminos);
  }

  @override
  Future<Either<Failure, List<Reserva>>> listarMisReservas() async {
    misReservasLlamadas++;
    return Right(misReservasLista);
  }

  @override
  Future<Either<Failure, List<Reserva>>> listarReservas({
    String? estado,
  }) async {
    gestionLlamadas++;
    return Right(
      estado == null
          ? gestionLista
          : gestionLista
                .where((reserva) => reserva.estado.valor == estado)
                .toList(),
    );
  }

  @override
  Future<Either<Failure, Reserva>> crearReserva({
    required String instalacionExtraId,
    required String unidadPrincipalId,
    required DateTime fecha,
    required int cantidadPersonas,
    required String motivo,
    required String nombreResponsable,
    required bool aceptaTerminos,
  }) async {
    crearLlamadas++;
    return Right(_reserva(id: 'nueva', espacioId: instalacionExtraId));
  }

  @override
  Future<Either<Failure, EspacioReservable>> actualizarPrecioReferencia({
    required String espacioId,
    required int precioReferencia,
  }) async {
    final actual = espacios.firstWhere((item) => item.id == espacioId);
    final actualizado = EspacioReservable(
      id: actual.id,
      nombre: actual.nombre,
      descripcion: actual.descripcion,
      capacidad: actual.capacidad,
      precioReferencia: precioReferencia,
      requiereAprobacion: actual.requiereAprobacion,
      diasAnticipacion: actual.diasAnticipacion,
      imagen: actual.imagen,
      atributos: actual.atributos,
    );
    espacios = espacios
        .map((item) => item.id == espacioId ? actualizado : item)
        .toList();
    return Right(actualizado);
  }

  BloqueoReserva _bloqueo({
    String id = 'bloqueo-1',
    DateTime? fecha,
    bool activo = true,
  }) {
    return BloqueoReserva(
      id: id,
      espacioId: '1',
      espacioNombre: 'Quincho',
      fecha: fecha ?? DateTime(2026, 12, 20),
      motivo: 'Mantenimiento',
      activo: activo,
      creadoPorNombre: 'Administrador',
      creadoEn: DateTime(2026, 12, 10),
      desbloqueadoPorNombre: activo ? null : 'Administrador',
      desbloqueadoEn: activo ? null : DateTime(2026, 12, 11),
    );
  }

  @override
  Future<Either<Failure, List<BloqueoReserva>>> listarBloqueos({
    String? espacioId,
    bool? activo,
  }) async {
    return Right(bloqueosLista);
  }

  @override
  Future<Either<Failure, BloqueoReserva>> bloquearDia({
    required String espacioId,
    required DateTime fecha,
    required String motivo,
  }) async {
    bloqueadaFecha = fecha.toIso8601String();
    final bloqueo = _bloqueo(fecha: fecha);
    bloqueosLista = [bloqueo, ...bloqueosLista];
    return Right(bloqueo);
  }

  @override
  Future<Either<Failure, BloqueoReserva>> desbloquearDia(String id) async {
    desbloqueadaId = id;
    final bloqueo = _bloqueo(id: id, activo: false);
    bloqueosLista = [bloqueo];
    return Right(bloqueo);
  }

  @override
  Future<Either<Failure, PagoReservaIniciado>> iniciarPagoReserva(
    String id,
  ) async {
    return const Right(
      PagoReservaIniciado(
        pagoId: 'pago-1',
        redirectUrl: 'https://webpay.test/pagar',
        monto: 30000,
      ),
    );
  }

  @override
  Future<Either<Failure, Reserva>> aprobarReserva(
    String id, {
    required int monto,
  }) async {
    aprobadaId = id;
    aprobadaMonto = monto;
    final actual = gestionLista.firstWhere((reserva) => reserva.id == id);
    final aprobada = _reserva(
      id: actual.id,
      espacioId: actual.espacioId,
      estado: EstadoReserva.aprobada,
      esPropia: actual.esPropia,
      puedeCancelar: actual.puedeCancelar,
    );
    gestionLista = _reemplazar(gestionLista, aprobada);
    return Right(aprobada);
  }

  @override
  Future<Either<Failure, Reserva>> rechazarReserva({
    required String id,
    required String motivo,
  }) async {
    rechazadaId = id;
    motivoRechazo = motivo;
    final actual = gestionLista.firstWhere((reserva) => reserva.id == id);
    final rechazada = _reserva(
      id: actual.id,
      espacioId: actual.espacioId,
      estado: EstadoReserva.rechazada,
      esPropia: actual.esPropia,
      puedeCancelar: false,
      motivoRechazo: motivo,
    );
    gestionLista = _reemplazar(gestionLista, rechazada);
    return Right(rechazada);
  }

  @override
  Future<Either<Failure, Reserva>> cancelarReserva(String id) async {
    canceladaId = id;
    final actual = misReservasLista.firstWhere((reserva) => reserva.id == id);
    final cancelada = _reserva(
      id: actual.id,
      espacioId: actual.espacioId,
      estado: EstadoReserva.cancelada,
      esPropia: actual.esPropia,
      puedeCancelar: false,
    );
    misReservasLista = _reemplazar(misReservasLista, cancelada);
    return Right(cancelada);
  }

  List<Reserva> _reemplazar(List<Reserva> reservas, Reserva actualizada) {
    return reservas
        .map((reserva) => reserva.id == actualizada.id ? actualizada : reserva)
        .toList();
  }
}

ReservasBloc _crearBloc(_FakeReservasRepository repository) {
  return ReservasBloc(
    listarEspacios: ListarEspaciosReservablesUseCase(repository),
    obtenerCalendario: ObtenerCalendarioEspacioUseCase(repository),
    listarUnidades: ListarUnidadesReservablesUseCase(repository),
    obtenerTerminos: ObtenerTerminosReservaUseCase(repository),
    listarMisReservas: ListarMisReservasUseCase(repository),
    listarGestion: ListarReservasGestionUseCase(repository),
    crear: CrearReservaUseCase(repository),
    aprobar: AprobarReservaUseCase(repository),
    rechazar: RechazarReservaUseCase(repository),
    cancelar: CancelarReservaUseCase(repository),
    actualizarPrecio: ActualizarPrecioReferenciaUseCase(repository),
    iniciarPago: IniciarPagoReservaUseCase(repository),
    listarBloqueos: ListarBloqueosReservaUseCase(repository),
    bloquearDia: BloquearDiaReservaUseCase(repository),
    desbloquearDia: DesbloquearDiaReservaUseCase(repository),
  );
}

void main() {
  late _FakeReservasRepository repository;
  late ReservasBloc bloc;
  late List<ReservasState> estados;

  setUp(() {
    repository = _FakeReservasRepository();
    bloc = _crearBloc(repository);
    estados = [];
    bloc.stream.listen(estados.add);
  });

  tearDown(() async {
    await bloc.close();
  });

  test('carga espacios, unidades y términos para un residente', () async {
    bloc.add(const ReservasSolicitadas(esGestor: false, puedeSolicitar: true));
    await pumpEventQueue();

    expect(estados.last.status, ReservasStatus.cargado);
    expect(estados.last.espacios, repository.espacios);
    expect(estados.last.unidades, repository.unidadesLista);
    expect(estados.last.terminos, repository.terminos);
    expect(estados.last.puedeSolicitar, isTrue);
    expect(repository.espaciosLlamados, 1);
    expect(repository.misReservasLlamadas, 1);
    expect(repository.unidadesLlamadas, 1);
    expect(repository.terminosLlamados, 1);
    expect(repository.gestionLlamadas, 0);
    expect(repository.calendarioLlamadas, 1);
    expect(estados.last.calendario?.espacio.id, _quincho.id);
    expect(estados.last.cargandoCalendario, isFalse);
  });

  test('un gestor sin permiso de solicitud solo carga la gestión', () async {
    repository.gestionLista = [_reserva()];

    bloc.add(const ReservasSolicitadas(esGestor: true, puedeSolicitar: false));
    await pumpEventQueue();

    expect(estados.last.esGestor, isTrue);
    expect(estados.last.puedeSolicitar, isFalse);
    expect(estados.last.vista, ReservasVista.gestion);
    expect(estados.last.pendientesGestion, hasLength(1));
    expect(repository.misReservasLlamadas, 0);
    expect(repository.unidadesLlamadas, 0);
    expect(repository.terminosLlamados, 0);
    expect(repository.gestionLlamadas, 1);
    expect(repository.calendarioLlamadas, 0);
    expect(estados.last.calendario, isNull);
  });

  test('abre el calendario del primer espacio y permite cambiarlo', () async {
    repository.espacios = const [_quincho, _piscina];

    bloc.add(const ReservasSolicitadas(esGestor: false, puedeSolicitar: true));
    await pumpEventQueue();

    expect(repository.calendarioLlamadas, 1);
    expect(estados.last.calendario?.espacio.id, _quincho.id);
    expect(estados.last.calendario?.dias, hasLength(1));

    bloc.add(const EspacioReservaSeleccionado(_piscina));
    await pumpEventQueue();

    expect(repository.calendarioLlamadas, 2);
    expect(estados.last.calendario?.espacio.id, _piscina.id);
    expect(estados.last.cargandoCalendario, isFalse);
  });

  test('crea una reserva y la agrega a mis reservas', () async {
    bloc.add(const ReservasSolicitadas(esGestor: false, puedeSolicitar: true));
    await pumpEventQueue();

    bloc.add(
      ReservaCreadaSolicitada(
        instalacionExtraId: '1',
        unidadPrincipalId: 'unidad-1',
        fecha: DateTime(2026, 12, 20),
        cantidadPersonas: 4,
        motivo: 'Cumpleaños',
        nombreResponsable: 'Ana Pérez',
        aceptaTerminos: true,
      ),
    );
    await pumpEventQueue();

    expect(repository.crearLlamadas, 1);
    expect(estados.last.creando, isFalse);
    expect(estados.last.mensaje, 'Solicitud de reserva enviada.');
    expect(estados.last.misReservas.first.id, 'nueva');
  });

  test('aprueba una reserva pendiente de la gestión', () async {
    repository.gestionLista = [_reserva()];
    bloc.add(const ReservasSolicitadas(esGestor: true, puedeSolicitar: false));
    await pumpEventQueue();

    bloc.add(const ReservaAprobarSolicitada(id: '1', monto: 30000));
    await pumpEventQueue();

    expect(repository.aprobadaId, '1');
    expect(estados.last.mensaje, 'Reserva aprobada.');
    expect(estados.last.procesandoId, isNull);
    expect(estados.last.pendientesGestion, isEmpty);
    expect(estados.last.reservasGestion.first.estado, EstadoReserva.aprobada);
  });

  test('rechaza una reserva con motivo obligatorio', () async {
    repository.gestionLista = [_reserva()];
    bloc.add(const ReservasSolicitadas(esGestor: true, puedeSolicitar: false));
    await pumpEventQueue();

    bloc.add(
      const ReservaRechazarSolicitada(
        id: '1',
        motivo: 'El espacio está en mantenimiento.',
      ),
    );
    await pumpEventQueue();

    expect(repository.rechazadaId, '1');
    expect(repository.motivoRechazo, 'El espacio está en mantenimiento.');
    expect(estados.last.mensaje, 'Reserva rechazada.');
    expect(estados.last.reservasGestion.first.estado, EstadoReserva.rechazada);
    expect(
      estados.last.reservasGestion.first.motivoRechazo,
      'El espacio está en mantenimiento.',
    );
  });

  test('cancela una reserva propia y actualiza el estado', () async {
    repository.misReservasLista = [_reserva(estado: EstadoReserva.aprobada)];
    bloc.add(const ReservasSolicitadas(esGestor: false, puedeSolicitar: true));
    await pumpEventQueue();

    bloc.add(const ReservaCancelarSolicitada('1'));
    await pumpEventQueue();

    expect(repository.canceladaId, '1');
    expect(estados.last.mensaje, 'Reserva cancelada.');
    expect(estados.last.misReservas.first.estado, EstadoReserva.cancelada);
  });

  test('aprueba con el monto indicado por el administrador', () async {
    repository.gestionLista = [_reserva()];
    bloc.add(const ReservasSolicitadas(esGestor: true, puedeSolicitar: false));
    await pumpEventQueue();

    bloc.add(const ReservaAprobarSolicitada(id: '1', monto: 30000));
    await pumpEventQueue();

    expect(repository.aprobadaMonto, 30000);
  });

  test('inicia el pago de una reserva y expone la URL de Webpay', () async {
    repository.misReservasLista = [_reserva(estado: EstadoReserva.aprobada)];
    bloc.add(const ReservasSolicitadas(esGestor: false, puedeSolicitar: true));
    await pumpEventQueue();

    bloc.add(const ReservaPagoSolicitado('1'));
    await pumpEventQueue();

    expect(estados.last.redirectUrlPago, 'https://webpay.test/pagar');
    expect(estados.last.procesandoId, isNull);
  });

  test('actualiza el precio de referencia del espacio', () async {
    bloc.add(const ReservasSolicitadas(esGestor: true, puedeSolicitar: false));
    await pumpEventQueue();

    bloc.add(
      const ReservaPrecioReferenciaActualizado(
        espacioId: '1',
        precioReferencia: 30000,
      ),
    );
    await pumpEventQueue();

    expect(estados.last.espacios.first.precioReferencia, 30000);
    expect(estados.last.mensaje, 'Precio de referencia actualizado.');
  });

  test('ordena mis reservas por creación más reciente', () async {
    repository.misReservasLista = [
      _reserva(id: '1', creadoEn: DateTime(2026, 12, 1)),
      _reserva(id: '3', creadoEn: DateTime(2026, 12, 3)),
      _reserva(id: '2', creadoEn: DateTime(2026, 12, 2)),
    ];

    bloc.add(const ReservasSolicitadas(esGestor: false, puedeSolicitar: true));
    await pumpEventQueue();

    expect(
      estados.last.misReservas.map((reserva) => reserva.id).toList(),
      ['3', '2', '1'],
    );
  });

  test('carga el historial de bloqueos', () async {
    repository.bloqueosLista = [
      BloqueoReserva(
        id: 'bloqueo-1',
        espacioId: '1',
        espacioNombre: 'Quincho',
        fecha: DateTime(2026, 12, 20),
        motivo: 'Mantenimiento',
        activo: true,
        creadoPorNombre: 'Administrador',
        creadoEn: DateTime(2026, 12, 10),
        desbloqueadoPorNombre: null,
        desbloqueadoEn: null,
      ),
    ];

    bloc.add(const BloqueosSolicitados());
    await pumpEventQueue();

    expect(estados.last.bloqueos, hasLength(1));
    expect(estados.last.bloqueos.first.motivo, 'Mantenimiento');
  });

  test('bloquea un día y refresca el historial', () async {
    bloc.add(const BloqueosSolicitados());
    await pumpEventQueue();

    bloc.add(
      BloqueoDiaSolicitado(
        espacioId: '1',
        fecha: DateTime(2026, 12, 20),
        motivo: 'Mantenimiento',
      ),
    );
    await pumpEventQueue();

    expect(repository.bloqueadaFecha, DateTime(2026, 12, 20).toIso8601String());
    expect(estados.last.mensaje, 'Día bloqueado.');
    expect(estados.last.bloqueos, hasLength(1));
  });

  test('desbloquea un día y actualiza el historial', () async {
    repository.bloqueosLista = [
      BloqueoReserva(
        id: 'bloqueo-1',
        espacioId: '1',
        espacioNombre: 'Quincho',
        fecha: DateTime(2026, 12, 20),
        motivo: 'Mantenimiento',
        activo: true,
        creadoPorNombre: 'Administrador',
        creadoEn: DateTime(2026, 12, 10),
        desbloqueadoPorNombre: null,
        desbloqueadoEn: null,
      ),
    ];
    bloc.add(const BloqueosSolicitados());
    await pumpEventQueue();

    bloc.add(const DesbloqueoDiaSolicitado('bloqueo-1'));
    await pumpEventQueue();

    expect(repository.desbloqueadaId, 'bloqueo-1');
    expect(estados.last.mensaje, 'Día desbloqueado.');
    expect(estados.last.bloqueos.first.activo, isFalse);
  });

  test('conserva el mensaje de error al fallar la carga', () async {
    repository.fallaEspacios = true;

    bloc.add(const ReservasSolicitadas(esGestor: false, puedeSolicitar: true));
    await pumpEventQueue();

    expect(estados.last.status, ReservasStatus.error);
    expect(estados.last.mensaje, 'Sin conexión.');
  });

  test(
    'refrescar no consulta mis reservas para un gestor sin solicitud',
    () async {
      bloc.add(
        const ReservasSolicitadas(esGestor: true, puedeSolicitar: false),
      );
      await pumpEventQueue();

      bloc.add(const ReservasRefrescadas());
      await pumpEventQueue();

      expect(repository.misReservasLlamadas, 0);
      expect(repository.gestionLlamadas, 2);
      expect(estados.last.status, ReservasStatus.cargado);
    },
  );
}
