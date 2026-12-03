// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/conserje.dart';
import '../../domain/usecases/cambiar_estado_conserje_usecase.dart';
import '../../domain/usecases/crear_conserje_usecase.dart';
import '../../domain/usecases/listar_conserjes_usecase.dart';
import '../../domain/usecases/vincular_conserje_usecase.dart';

sealed class ConserjesEvent extends Equatable {
  const ConserjesEvent();

  @override
  List<Object?> get props => [];
}

final class ConserjesSolicitados extends ConserjesEvent {
  const ConserjesSolicitados();
}

final class ConserjeCreadoSolicitado extends ConserjesEvent {
  const ConserjeCreadoSolicitado({
    required this.nombre,
    required this.email,
    required this.password,
    required this.rut,
  });

  final String nombre;
  final String email;
  final String password;
  final String rut;

  @override
  List<Object?> get props => [nombre, email, password, rut];
}

final class ConserjeVinculadoSolicitado extends ConserjesEvent {
  const ConserjeVinculadoSolicitado(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class ConserjeEstadoCambiadoSolicitado extends ConserjesEvent {
  const ConserjeEstadoCambiadoSolicitado({
    required this.id,
    required this.estado,
  });

  final String id;
  final String estado;

  @override
  List<Object?> get props => [id, estado];
}

final class MensajeConserjesConsumido extends ConserjesEvent {
  const MensajeConserjesConsumido();
}

enum ConserjesStatus { inicial, cargando, cargado, error }

class ConserjesState extends Equatable {
  const ConserjesState({
    this.status = ConserjesStatus.inicial,
    this.conserjes = const [],
    this.mensaje,
    this.mensajeEsError = false,
    this.guardando = false,
    this.procesandoId,
  });

  final ConserjesStatus status;
  final List<Conserje> conserjes;
  final String? mensaje;
  final bool mensajeEsError;
  final bool guardando;
  final String? procesandoId;

  bool get cargando => status == ConserjesStatus.cargando;
  bool get tieneError => status == ConserjesStatus.error;
  bool get tieneConserjes => conserjes.isNotEmpty;

  ConserjesState copyWith({
    ConserjesStatus? status,
    List<Conserje>? conserjes,
    String? mensaje,
    bool? mensajeEsError,
    bool limpiarMensaje = false,
    bool? guardando,
    String? procesandoId,
    bool limpiarProcesando = false,
  }) {
    return ConserjesState(
      status: status ?? this.status,
      conserjes: conserjes ?? this.conserjes,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
      mensajeEsError: limpiarMensaje
          ? false
          : (mensajeEsError ?? this.mensajeEsError),
      guardando: guardando ?? this.guardando,
      procesandoId: limpiarProcesando
          ? null
          : (procesandoId ?? this.procesandoId),
    );
  }

  @override
  List<Object?> get props => [
    status,
    conserjes,
    mensaje,
    mensajeEsError,
    guardando,
    procesandoId,
  ];
}

class ConserjesBloc extends Bloc<ConserjesEvent, ConserjesState> {
  ConserjesBloc({
    required ListarConserjesUseCase listarConserjes,
    required CrearConserjeUseCase crearConserje,
    required VincularConserjeUseCase vincularConserje,
    required CambiarEstadoConserjeUseCase cambiarEstadoConserje,
  }) : _listarConserjes = listarConserjes,
       _crearConserje = crearConserje,
       _vincularConserje = vincularConserje,
       _cambiarEstadoConserje = cambiarEstadoConserje,
       super(const ConserjesState()) {
    on<ConserjesSolicitados>(_onSolicitados);
    on<ConserjeCreadoSolicitado>(_onCreado);
    on<ConserjeVinculadoSolicitado>(_onVinculado);
    on<ConserjeEstadoCambiadoSolicitado>(_onEstadoCambiado);
    on<MensajeConserjesConsumido>(_onMensajeConsumido);
  }

  final ListarConserjesUseCase _listarConserjes;
  final CrearConserjeUseCase _crearConserje;
  final VincularConserjeUseCase _vincularConserje;
  final CambiarEstadoConserjeUseCase _cambiarEstadoConserje;

  Future<void> _onSolicitados(
    ConserjesSolicitados event,
    Emitter<ConserjesState> emit,
  ) async {
    emit(
      state.copyWith(status: ConserjesStatus.cargando, limpiarMensaje: true),
    );

    final resultado = await _listarConserjes();

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: ConserjesStatus.error,
          mensaje: failure.message,
          mensajeEsError: true,
        ),
      ),
      (conserjes) => emit(
        state.copyWith(status: ConserjesStatus.cargado, conserjes: conserjes),
      ),
    );
  }

  Future<void> _onCreado(
    ConserjeCreadoSolicitado event,
    Emitter<ConserjesState> emit,
  ) async {
    emit(state.copyWith(guardando: true, limpiarMensaje: true));

    final resultado = await _crearConserje(
      nombre: event.nombre,
      email: event.email,
      password: event.password,
      rut: event.rut,
    );

    await resultado.fold(
      (failure) async => emit(
        state.copyWith(
          guardando: false,
          mensaje: failure.message,
          mensajeEsError: true,
        ),
      ),
      (_) async {
        await _recargar(emit);
        emit(
          state.copyWith(
            guardando: false,
            mensaje: 'Conserje registrado en el proyecto.',
            mensajeEsError: false,
          ),
        );
      },
    );
  }

  Future<void> _onVinculado(
    ConserjeVinculadoSolicitado event,
    Emitter<ConserjesState> emit,
  ) async {
    emit(state.copyWith(guardando: true, limpiarMensaje: true));

    final resultado = await _vincularConserje(event.email);

    await resultado.fold(
      (failure) async => emit(
        state.copyWith(
          guardando: false,
          mensaje: failure.message,
          mensajeEsError: true,
        ),
      ),
      (_) async {
        await _recargar(emit);
        emit(
          state.copyWith(
            guardando: false,
            mensaje: 'Conserje vinculado al proyecto.',
            mensajeEsError: false,
          ),
        );
      },
    );
  }

  Future<void> _onEstadoCambiado(
    ConserjeEstadoCambiadoSolicitado event,
    Emitter<ConserjesState> emit,
  ) async {
    emit(state.copyWith(procesandoId: event.id, limpiarMensaje: true));

    final resultado = await _cambiarEstadoConserje(
      id: event.id,
      estado: event.estado,
    );

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          limpiarProcesando: true,
          mensaje: failure.message,
          mensajeEsError: true,
        ),
      ),
      (actualizado) => emit(
        state.copyWith(
          limpiarProcesando: true,
          conserjes: state.conserjes
              .map(
                (conserje) =>
                    conserje.id == actualizado.id ? actualizado : conserje,
              )
              .toList(growable: false),
          mensaje: actualizado.estaActivo
              ? 'Conserje activado en el proyecto.'
              : 'Conserje desactivado en el proyecto.',
          mensajeEsError: false,
        ),
      ),
    );
  }

  void _onMensajeConsumido(
    MensajeConserjesConsumido event,
    Emitter<ConserjesState> emit,
  ) {
    emit(state.copyWith(limpiarMensaje: true));
  }

  Future<void> _recargar(Emitter<ConserjesState> emit) async {
    final resultado = await _listarConserjes();

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: ConserjesStatus.error,
          mensaje: failure.message,
          mensajeEsError: true,
        ),
      ),
      (conserjes) => emit(
        state.copyWith(status: ConserjesStatus.cargado, conserjes: conserjes),
      ),
    );
  }
}
