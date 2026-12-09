import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

// El constructor expone nombres legibles y asigna a campos privados.
// ignore_for_file: prefer_initializing_formals

import '../../../../core/errors/failures.dart';
import '../../domain/entities/bloqueo_reserva.dart';
import '../../domain/entities/espacio_reservable.dart';
import '../../domain/entities/reserva.dart';
import '../../domain/usecases/actualizar_precio_referencia_usecase.dart';
import '../../domain/usecases/aprobar_reserva_usecase.dart';
import '../../domain/usecases/bloquear_dia_reserva_usecase.dart';
import '../../domain/usecases/cancelar_reserva_usecase.dart';
import '../../domain/usecases/crear_reserva_usecase.dart';
import '../../domain/usecases/desbloquear_dia_reserva_usecase.dart';
import '../../domain/usecases/iniciar_pago_reserva_usecase.dart';
import '../../domain/usecases/listar_bloqueos_reserva_usecase.dart';
import '../../domain/usecases/listar_espacios_reservables_usecase.dart';
import '../../domain/usecases/listar_mis_reservas_usecase.dart';
import '../../domain/usecases/listar_reservas_gestion_usecase.dart';
import '../../domain/usecases/listar_unidades_reservables_usecase.dart';
import '../../domain/usecases/obtener_calendario_espacio_usecase.dart';
import '../../domain/usecases/obtener_terminos_reserva_usecase.dart';
import '../../domain/usecases/rechazar_reserva_usecase.dart';

enum ReservasStatus { inicial, cargando, cargado, error }

enum ReservasVista { espacios, misReservas, gestion }

sealed class ReservasEvent {
  const ReservasEvent();
}

final class ReservasSolicitadas extends ReservasEvent {
  const ReservasSolicitadas({
    required this.esGestor,
    required this.puedeSolicitar,
  });

  final bool esGestor;
  final bool puedeSolicitar;
}

final class VistaReservasCambiada extends ReservasEvent {
  const VistaReservasCambiada(this.vista);

  final ReservasVista vista;
}

final class EspacioReservaSeleccionado extends ReservasEvent {
  const EspacioReservaSeleccionado(this.espacio);

  final EspacioReservable espacio;
}

final class PeriodoReservaCambiado extends ReservasEvent {
  const PeriodoReservaCambiado({required this.anio, required this.mes});

  final int anio;
  final int mes;
}

final class MesReservaMovido extends ReservasEvent {
  const MesReservaMovido(this.delta);

  final int delta;
}

final class ReservaCreadaSolicitada extends ReservasEvent {
  const ReservaCreadaSolicitada({
    required this.instalacionExtraId,
    required this.unidadPrincipalId,
    required this.fecha,
    required this.cantidadPersonas,
    required this.motivo,
    required this.nombreResponsable,
    required this.aceptaTerminos,
  });

  final String instalacionExtraId;
  final String unidadPrincipalId;
  final DateTime fecha;
  final int cantidadPersonas;
  final String motivo;
  final String nombreResponsable;
  final bool aceptaTerminos;
}

final class ReservaAprobarSolicitada extends ReservasEvent {
  const ReservaAprobarSolicitada({required this.id, required this.monto});

  final String id;
  final int monto;
}

final class ReservaPagoSolicitado extends ReservasEvent {
  const ReservaPagoSolicitado(this.id);

  final String id;
}

final class ReservaPagoRedirectConsumido extends ReservasEvent {
  const ReservaPagoRedirectConsumido();
}

final class ReservaPrecioReferenciaActualizado extends ReservasEvent {
  const ReservaPrecioReferenciaActualizado({
    required this.espacioId,
    required this.precioReferencia,
  });

  final String espacioId;
  final int precioReferencia;
}

final class ReservaRechazarSolicitada extends ReservasEvent {
  const ReservaRechazarSolicitada({required this.id, required this.motivo});

  final String id;
  final String motivo;
}

final class ReservaCancelarSolicitada extends ReservasEvent {
  const ReservaCancelarSolicitada(this.id);

  final String id;
}

final class BloqueosSolicitados extends ReservasEvent {
  const BloqueosSolicitados({this.espacioId});

  final String? espacioId;
}

final class BloqueoDiaSolicitado extends ReservasEvent {
  const BloqueoDiaSolicitado({
    required this.espacioId,
    required this.fecha,
    required this.motivo,
  });

  final String espacioId;
  final DateTime fecha;
  final String motivo;
}

final class DesbloqueoDiaSolicitado extends ReservasEvent {
  const DesbloqueoDiaSolicitado(this.id);

  final String id;
}

final class ReservasRefrescadas extends ReservasEvent {
  const ReservasRefrescadas();
}

final class MensajeReservasConsumido extends ReservasEvent {
  const MensajeReservasConsumido();
}

class ReservasState extends Equatable {
  const ReservasState({
    this.status = ReservasStatus.inicial,
    this.vista = ReservasVista.espacios,
    this.espacios = const [],
    this.misReservas = const [],
    this.reservasGestion = const [],
    this.bloqueos = const [],
    this.unidades = const [],
    this.terminos,
    this.calendario,
    this.anio = 0,
    this.mes = 0,
    this.cargandoCalendario = false,
    this.cargandoBloqueos = false,
    this.creando = false,
    this.procesandoId,
    this.procesandoBloqueoId,
    this.mensaje,
    this.redirectUrlPago,
    this.esGestor = false,
    this.puedeSolicitar = false,
  });

  final ReservasStatus status;
  final ReservasVista vista;
  final List<EspacioReservable> espacios;
  final List<Reserva> misReservas;
  final List<Reserva> reservasGestion;
  final List<BloqueoReserva> bloqueos;
  final List<UnidadReservable> unidades;
  final TerminosReserva? terminos;
  final CalendarioEspacio? calendario;
  final int anio;
  final int mes;
  final bool cargandoCalendario;
  final bool cargandoBloqueos;
  final bool creando;
  final String? procesandoId;
  final String? procesandoBloqueoId;
  final String? mensaje;
  final String? redirectUrlPago;
  final bool esGestor;
  final bool puedeSolicitar;

  bool get cargando => status == ReservasStatus.cargando;
  bool get tieneError => status == ReservasStatus.error;
  bool get ocupado => creando || procesandoId != null;

  List<Reserva> get pendientesGestion => reservasGestion
      .where((reserva) => reserva.estado == EstadoReserva.pendiente)
      .toList(growable: false);

  ReservasState copyWith({
    ReservasStatus? status,
    ReservasVista? vista,
    List<EspacioReservable>? espacios,
    List<Reserva>? misReservas,
    List<Reserva>? reservasGestion,
    List<BloqueoReserva>? bloqueos,
    List<UnidadReservable>? unidades,
    TerminosReserva? terminos,
    CalendarioEspacio? calendario,
    int? anio,
    int? mes,
    bool? cargandoCalendario,
    bool? cargandoBloqueos,
    bool? creando,
    String? procesandoId,
    bool limpiarProcesando = false,
    String? procesandoBloqueoId,
    bool limpiarProcesandoBloqueo = false,
    String? mensaje,
    bool limpiarMensaje = false,
    String? redirectUrlPago,
    bool limpiarRedirect = false,
    bool? esGestor,
    bool? puedeSolicitar,
  }) {
    return ReservasState(
      status: status ?? this.status,
      vista: vista ?? this.vista,
      espacios: espacios ?? this.espacios,
      misReservas: misReservas ?? this.misReservas,
      reservasGestion: reservasGestion ?? this.reservasGestion,
      bloqueos: bloqueos ?? this.bloqueos,
      unidades: unidades ?? this.unidades,
      terminos: terminos ?? this.terminos,
      calendario: calendario ?? this.calendario,
      anio: anio ?? this.anio,
      mes: mes ?? this.mes,
      cargandoCalendario: cargandoCalendario ?? this.cargandoCalendario,
      cargandoBloqueos: cargandoBloqueos ?? this.cargandoBloqueos,
      creando: creando ?? this.creando,
      procesandoId: limpiarProcesando
          ? null
          : (procesandoId ?? this.procesandoId),
      procesandoBloqueoId: limpiarProcesandoBloqueo
          ? null
          : (procesandoBloqueoId ?? this.procesandoBloqueoId),
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
      redirectUrlPago: limpiarRedirect
          ? null
          : (redirectUrlPago ?? this.redirectUrlPago),
      esGestor: esGestor ?? this.esGestor,
      puedeSolicitar: puedeSolicitar ?? this.puedeSolicitar,
    );
  }

  @override
  List<Object?> get props => [
    status,
    vista,
    espacios,
    misReservas,
    reservasGestion,
    bloqueos,
    unidades,
    terminos,
    calendario,
    anio,
    mes,
    cargandoCalendario,
    cargandoBloqueos,
    creando,
    procesandoId,
    procesandoBloqueoId,
    mensaje,
    redirectUrlPago,
    esGestor,
    puedeSolicitar,
  ];
}

class ReservasBloc extends Bloc<ReservasEvent, ReservasState> {
  ReservasBloc({
    required ListarEspaciosReservablesUseCase listarEspacios,
    required ObtenerCalendarioEspacioUseCase obtenerCalendario,
    required ListarUnidadesReservablesUseCase listarUnidades,
    required ObtenerTerminosReservaUseCase obtenerTerminos,
    required ListarMisReservasUseCase listarMisReservas,
    required ListarReservasGestionUseCase listarGestion,
    required CrearReservaUseCase crear,
    required AprobarReservaUseCase aprobar,
    required RechazarReservaUseCase rechazar,
    required CancelarReservaUseCase cancelar,
    required ActualizarPrecioReferenciaUseCase actualizarPrecio,
    required IniciarPagoReservaUseCase iniciarPago,
    required ListarBloqueosReservaUseCase listarBloqueos,
    required BloquearDiaReservaUseCase bloquearDia,
    required DesbloquearDiaReservaUseCase desbloquearDia,
  }) : _listarEspacios = listarEspacios,
       _obtenerCalendario = obtenerCalendario,
       _listarUnidades = listarUnidades,
       _obtenerTerminos = obtenerTerminos,
       _listarMisReservas = listarMisReservas,
       _listarGestion = listarGestion,
       _crear = crear,
       _aprobar = aprobar,
       _rechazar = rechazar,
       _cancelar = cancelar,
       _actualizarPrecio = actualizarPrecio,
       _iniciarPago = iniciarPago,
       _listarBloqueos = listarBloqueos,
       _bloquearDia = bloquearDia,
       _desbloquearDia = desbloquearDia,
       super(const ReservasState()) {
    on<ReservasSolicitadas>(_cargar);
    on<VistaReservasCambiada>(_cambiarVista);
    on<EspacioReservaSeleccionado>(_seleccionarEspacio);
    on<PeriodoReservaCambiado>(_cambiarPeriodo);
    on<MesReservaMovido>(_moverMes);
    on<ReservaCreadaSolicitada>(_crearReserva);
    on<ReservaAprobarSolicitada>(_aprobarReserva);
    on<ReservaRechazarSolicitada>(_rechazarReserva);
    on<ReservaCancelarSolicitada>(_cancelarReserva);
    on<ReservaPagoSolicitado>(_pagarReserva);
    on<ReservaPrecioReferenciaActualizado>(_actualizarPrecioReferencia);
    on<BloqueosSolicitados>(_cargarBloqueos);
    on<BloqueoDiaSolicitado>(_bloquearDiaReserva);
    on<DesbloqueoDiaSolicitado>(_desbloquearDiaReserva);
    on<ReservaPagoRedirectConsumido>(
      (event, emit) => emit(state.copyWith(limpiarRedirect: true)),
    );
    on<ReservasRefrescadas>(_refrescar);
    on<MensajeReservasConsumido>(
      (event, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ListarEspaciosReservablesUseCase _listarEspacios;
  final ObtenerCalendarioEspacioUseCase _obtenerCalendario;
  final ListarUnidadesReservablesUseCase _listarUnidades;
  final ObtenerTerminosReservaUseCase _obtenerTerminos;
  final ListarMisReservasUseCase _listarMisReservas;
  final ListarReservasGestionUseCase _listarGestion;
  final CrearReservaUseCase _crear;
  final AprobarReservaUseCase _aprobar;
  final RechazarReservaUseCase _rechazar;
  final CancelarReservaUseCase _cancelar;
  final ActualizarPrecioReferenciaUseCase _actualizarPrecio;
  final IniciarPagoReservaUseCase _iniciarPago;
  final ListarBloqueosReservaUseCase _listarBloqueos;
  final BloquearDiaReservaUseCase _bloquearDia;
  final DesbloquearDiaReservaUseCase _desbloquearDia;

  Future<void> _cargar(
    ReservasSolicitadas event,
    Emitter<ReservasState> emit,
  ) async {
    final ahora = DateTime.now();
    emit(
      state.copyWith(
        status: ReservasStatus.cargando,
        esGestor: event.esGestor,
        puedeSolicitar: event.puedeSolicitar,
        anio: state.anio == 0 ? ahora.year : state.anio,
        mes: state.mes == 0 ? ahora.month : state.mes,
        vista: event.puedeSolicitar ? state.vista : ReservasVista.gestion,
      ),
    );

    final espacios = await _listarEspacios();
    final misReservas = event.puedeSolicitar
        ? await _listarMisReservas()
        : null;
    final unidades = event.puedeSolicitar ? await _listarUnidades() : null;
    final terminos = event.puedeSolicitar ? await _obtenerTerminos() : null;
    final gestion = event.esGestor ? await _listarGestion() : null;

    String? error;
    espacios.fold((failure) => error = failure.message, (resultado) {
      emit(state.copyWith(espacios: resultado));
    });
    misReservas?.fold((failure) => error ??= failure.message, (resultado) {
      emit(state.copyWith(misReservas: _ordenarMisReservas(resultado)));
    });
    unidades?.fold((failure) => error ??= failure.message, (resultado) {
      emit(state.copyWith(unidades: resultado));
    });
    terminos?.fold((failure) => error ??= failure.message, (resultado) {
      emit(state.copyWith(terminos: resultado));
    });
    gestion?.fold((failure) => error ??= failure.message, (resultado) {
      emit(state.copyWith(reservasGestion: resultado));
    });

    emit(
      state.copyWith(
        status: error == null ? ReservasStatus.cargado : ReservasStatus.error,
        mensaje: error,
      ),
    );

    await _abrirCalendarioInicial(emit);
  }

  Future<void> _cambiarVista(
    VistaReservasCambiada event,
    Emitter<ReservasState> emit,
  ) async {
    if (state.vista == event.vista) return;
    emit(state.copyWith(vista: event.vista));
    if (event.vista == ReservasVista.espacios) {
      await _abrirCalendarioInicial(emit);
    }
  }

  Future<void> _seleccionarEspacio(
    EspacioReservaSeleccionado event,
    Emitter<ReservasState> emit,
  ) async {
    emit(
      state.copyWith(
        calendario: CalendarioEspacio(
          espacio: event.espacio,
          anio: state.anio,
          mes: state.mes,
          dias: const [],
        ),
        limpiarMensaje: true,
      ),
    );
    await _cargarCalendario(event.espacio, emit);
  }

  Future<void> _cambiarPeriodo(
    PeriodoReservaCambiado event,
    Emitter<ReservasState> emit,
  ) async {
    emit(state.copyWith(anio: event.anio, mes: event.mes));
    if (state.calendario == null) return;
    await _cargarCalendario(state.calendario!.espacio, emit);
  }

  Future<void> _moverMes(
    MesReservaMovido event,
    Emitter<ReservasState> emit,
  ) async {
    var anio = state.anio;
    var mes = state.mes + event.delta;
    while (mes < 1) {
      mes += 12;
      anio -= 1;
    }
    while (mes > 12) {
      mes -= 12;
      anio += 1;
    }
    emit(state.copyWith(anio: anio, mes: mes));
    if (state.calendario == null) return;
    await _cargarCalendario(state.calendario!.espacio, emit);
  }

  Future<void> _cargarCalendario(
    EspacioReservable espacio,
    Emitter<ReservasState> emit,
  ) async {
    emit(state.copyWith(cargandoCalendario: true, limpiarMensaje: true));
    final resultado = await _obtenerCalendario(
      espacioId: espacio.id,
      anio: state.anio,
      mes: state.mes,
    );
    resultado.fold(
      (failure) => emit(
        state.copyWith(cargandoCalendario: false, mensaje: failure.message),
      ),
      (calendario) => emit(
        state.copyWith(
          cargandoCalendario: false,
          calendario: calendario,
          anio: calendario.anio,
          mes: calendario.mes,
        ),
      ),
    );
  }

  Future<void> _crearReserva(
    ReservaCreadaSolicitada event,
    Emitter<ReservasState> emit,
  ) async {
    emit(state.copyWith(creando: true, limpiarMensaje: true));
    final resultado = await _crear(
      instalacionExtraId: event.instalacionExtraId,
      unidadPrincipalId: event.unidadPrincipalId,
      fecha: event.fecha,
      cantidadPersonas: event.cantidadPersonas,
      motivo: event.motivo,
      nombreResponsable: event.nombreResponsable,
      aceptaTerminos: event.aceptaTerminos,
    );

    final reserva = resultado.fold<Reserva?>((failure) {
      emit(state.copyWith(creando: false, mensaje: failure.message));
      return null;
    }, (reserva) => reserva);

    if (reserva == null) return;

    emit(
      state.copyWith(
        creando: false,
        misReservas: _ordenarMisReservas([
          reserva,
          ...state.misReservas.where((r) => r.id != reserva.id),
        ]),
        mensaje: reserva.estado == EstadoReserva.pendiente
            ? 'Solicitud de reserva enviada.'
            : 'Reserva confirmada.',
      ),
    );

    await _refrescarCalendarioActual(emit);
    if (state.esGestor) await _refrescarGestion(emit);
  }

  Future<void> _cargarBloqueos(
    BloqueosSolicitados event,
    Emitter<ReservasState> emit,
  ) async {
    emit(state.copyWith(cargandoBloqueos: true, limpiarMensaje: true));
    final resultado = await _listarBloqueos(espacioId: event.espacioId);

    resultado.fold(
      (failure) => emit(
        state.copyWith(cargandoBloqueos: false, mensaje: failure.message),
      ),
      (bloqueos) => emit(
        state.copyWith(cargandoBloqueos: false, bloqueos: bloqueos),
      ),
    );
  }

  Future<void> _bloquearDiaReserva(
    BloqueoDiaSolicitado event,
    Emitter<ReservasState> emit,
  ) async {
    emit(
      state.copyWith(
        procesandoBloqueoId: event.fecha.toIso8601String(),
        limpiarMensaje: true,
      ),
    );

    final resultado = await _bloquearDia(
      espacioId: event.espacioId,
      fecha: event.fecha,
      motivo: event.motivo,
    );

    final bloqueo = resultado.fold<BloqueoReserva?>((failure) {
      emit(
        state.copyWith(
          limpiarProcesandoBloqueo: true,
          mensaje: failure.message,
        ),
      );
      return null;
    }, (bloqueo) => bloqueo);

    if (bloqueo == null) return;

    emit(
      state.copyWith(
        limpiarProcesandoBloqueo: true,
        mensaje: 'Día bloqueado.',
      ),
    );
    await _refrescarCalendarioActual(emit);
    await _recargarHistorialBloqueos(emit);
  }

  Future<void> _desbloquearDiaReserva(
    DesbloqueoDiaSolicitado event,
    Emitter<ReservasState> emit,
  ) async {
    emit(
      state.copyWith(
        procesandoBloqueoId: event.id,
        limpiarMensaje: true,
      ),
    );

    final resultado = await _desbloquearDia(event.id);

    final bloqueo = resultado.fold<BloqueoReserva?>((failure) {
      emit(
        state.copyWith(
          limpiarProcesandoBloqueo: true,
          mensaje: failure.message,
        ),
      );
      return null;
    }, (bloqueo) => bloqueo);

    if (bloqueo == null) return;

    emit(
      state.copyWith(
        limpiarProcesandoBloqueo: true,
        mensaje: 'Día desbloqueado.',
      ),
    );
    await _refrescarCalendarioActual(emit);
    await _recargarHistorialBloqueos(emit);
  }

  Future<void> _recargarHistorialBloqueos(Emitter<ReservasState> emit) async {
    final resultado = await _listarBloqueos();
    resultado.fold(
      (_) {},
      (bloqueos) => emit(state.copyWith(bloqueos: bloqueos)),
    );
  }

  Future<void> _aprobarReserva(
    ReservaAprobarSolicitada event,
    Emitter<ReservasState> emit,
  ) async {
    emit(state.copyWith(procesandoId: event.id, limpiarMensaje: true));
    final resultado = await _aprobar(event.id, monto: event.monto);
    _aplicarCambioGestion(emit, resultado, 'Reserva aprobada.');
  }

  Future<void> _pagarReserva(
    ReservaPagoSolicitado event,
    Emitter<ReservasState> emit,
  ) async {
    emit(state.copyWith(procesandoId: event.id, limpiarMensaje: true));
    final resultado = await _iniciarPago(event.id);
    resultado.fold(
      (failure) => emit(
        state.copyWith(limpiarProcesando: true, mensaje: failure.message),
      ),
      (pago) => emit(
        state.copyWith(
          limpiarProcesando: true,
          redirectUrlPago: pago.redirectUrl,
        ),
      ),
    );
  }

  Future<void> _actualizarPrecioReferencia(
    ReservaPrecioReferenciaActualizado event,
    Emitter<ReservasState> emit,
  ) async {
    emit(state.copyWith(limpiarMensaje: true));
    final resultado = await _actualizarPrecio(
      espacioId: event.espacioId,
      precioReferencia: event.precioReferencia,
    );
    resultado.fold(
      (failure) => emit(state.copyWith(mensaje: failure.message)),
      (espacio) => emit(
        state.copyWith(
          espacios: state.espacios
              .map((item) => item.id == espacio.id ? espacio : item)
              .toList(growable: false),
          mensaje: 'Precio de referencia actualizado.',
        ),
      ),
    );
  }

  Future<void> _rechazarReserva(
    ReservaRechazarSolicitada event,
    Emitter<ReservasState> emit,
  ) async {
    emit(state.copyWith(procesandoId: event.id, limpiarMensaje: true));
    final resultado = await _rechazar(id: event.id, motivo: event.motivo);
    _aplicarCambioGestion(emit, resultado, 'Reserva rechazada.');
  }

  Future<void> _cancelarReserva(
    ReservaCancelarSolicitada event,
    Emitter<ReservasState> emit,
  ) async {
    emit(state.copyWith(procesandoId: event.id, limpiarMensaje: true));
    final resultado = await _cancelar(event.id);

    final reserva = resultado.fold<Reserva?>((failure) {
      emit(state.copyWith(limpiarProcesando: true, mensaje: failure.message));
      return null;
    }, (reserva) => reserva);

    if (reserva == null) return;

    emit(
      state.copyWith(
        misReservas: _ordenarMisReservas(
          _reemplazar(state.misReservas, reserva),
        ),
        reservasGestion: _reemplazar(state.reservasGestion, reserva),
        limpiarProcesando: true,
        mensaje: 'Reserva cancelada.',
      ),
    );
    await _refrescarCalendarioActual(emit);
  }

  Future<void> _aplicarCambioGestion(
    Emitter<ReservasState> emit,
    Either<Failure, Reserva> resultado,
    String mensaje,
  ) async {
    final reserva = resultado.fold<Reserva?>((failure) {
      emit(state.copyWith(limpiarProcesando: true, mensaje: failure.message));
      return null;
    }, (reserva) => reserva);

    if (reserva == null) return;

    emit(
      state.copyWith(
        reservasGestion: _reemplazar(state.reservasGestion, reserva),
        misReservas: _ordenarMisReservas(
          _reemplazar(state.misReservas, reserva),
        ),
        limpiarProcesando: true,
        mensaje: mensaje,
      ),
    );
    await _refrescarCalendarioActual(emit);
  }

  Future<void> _refrescar(
    ReservasRefrescadas event,
    Emitter<ReservasState> emit,
  ) async {
    emit(state.copyWith(status: ReservasStatus.cargando, limpiarMensaje: true));
    final espacios = await _listarEspacios();
    final misReservas = state.puedeSolicitar
        ? await _listarMisReservas()
        : null;
    final gestion = state.esGestor ? await _listarGestion() : null;

    String? error;
    espacios.fold((failure) => error = failure.message, (resultado) {
      emit(state.copyWith(espacios: resultado));
    });
    misReservas?.fold((failure) => error ??= failure.message, (resultado) {
      emit(state.copyWith(misReservas: _ordenarMisReservas(resultado)));
    });
    gestion?.fold((failure) => error ??= failure.message, (resultado) {
      emit(state.copyWith(reservasGestion: resultado));
    });

    emit(
      state.copyWith(
        status: error == null ? ReservasStatus.cargado : ReservasStatus.error,
        mensaje: error,
      ),
    );
    await _refrescarCalendarioActual(emit);
    await _abrirCalendarioInicial(emit);
  }

  Future<void> _abrirCalendarioInicial(Emitter<ReservasState> emit) async {
    if (!state.puedeSolicitar ||
        state.vista != ReservasVista.espacios ||
        state.calendario != null ||
        state.espacios.isEmpty) {
      return;
    }

    await _seleccionarEspacio(
      EspacioReservaSeleccionado(state.espacios.first),
      emit,
    );
  }

  Future<void> _refrescarCalendarioActual(Emitter<ReservasState> emit) async {
    final calendario = state.calendario;
    if (calendario == null) return;

    final resultado = await _obtenerCalendario(
      espacioId: calendario.espacio.id,
      anio: state.anio,
      mes: state.mes,
    );
    resultado.fold(
      (_) {},
      (actualizado) => emit(state.copyWith(calendario: actualizado)),
    );
  }

  Future<void> _refrescarGestion(Emitter<ReservasState> emit) async {
    final resultado = await _listarGestion();
    resultado.fold(
      (_) {},
      (reservas) => emit(state.copyWith(reservasGestion: reservas)),
    );
  }

  List<Reserva> _ordenarMisReservas(List<Reserva> reservas) {
    final ordenadas = [...reservas];
    ordenadas.sort((a, b) {
      final fechaA = a.creadoEn;
      final fechaB = b.creadoEn;

      if (fechaA != null && fechaB != null && fechaA != fechaB) {
        return fechaB.compareTo(fechaA);
      }
      if (fechaA != null && fechaB == null) return -1;
      if (fechaA == null && fechaB != null) return 1;

      final idA = int.tryParse(a.id) ?? 0;
      final idB = int.tryParse(b.id) ?? 0;
      return idB.compareTo(idA);
    });
    return ordenadas;
  }

  List<Reserva> _reemplazar(List<Reserva> reservas, Reserva actualizada) {
    final existe = reservas.any((reserva) => reserva.id == actualizada.id);
    if (!existe) return [actualizada, ...reservas];
    return reservas
        .map((reserva) => reserva.id == actualizada.id ? actualizada : reserva)
        .toList(growable: false);
  }
}
