// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/votacion.dart';
import '../../domain/usecases/crear_votacion_usecase.dart';
import '../../domain/usecases/emitir_voto_usecase.dart';
import '../../domain/usecases/listar_votaciones_usecase.dart';

sealed class VotacionesEvent extends Equatable {
  const VotacionesEvent();

  @override
  List<Object?> get props => [];
}

class VotacionesSolicitadas extends VotacionesEvent {
  const VotacionesSolicitadas({required this.filtro});

  final String filtro;

  @override
  List<Object?> get props => [filtro];
}

class VotoEmitido extends VotacionesEvent {
  const VotoEmitido({required this.votacionId, required this.opcionId});

  final String votacionId;
  final String opcionId;

  @override
  List<Object?> get props => [votacionId, opcionId];
}

class VotacionCreada extends VotacionesEvent {
  const VotacionCreada({
    required this.titulo,
    required this.descripcion,
    required this.fechaInicio,
    required this.fechaFin,
    required this.opciones,
  });

  final String titulo;
  final String descripcion;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final List<String> opciones;

  @override
  List<Object?> get props => [
    titulo,
    descripcion,
    fechaInicio,
    fechaFin,
    opciones.join('|'),
  ];
}

class VotacionesLimpiadas extends VotacionesEvent {
  const VotacionesLimpiadas();
}

enum VotacionesStatus { inicial, cargando, cargado, guardando, error }

class VotacionesState extends Equatable {
  const VotacionesState({
    this.status = VotacionesStatus.inicial,
    this.filtro = 'activas',
    this.votaciones = const [],
    this.mensaje,
  });

  final VotacionesStatus status;
  final String filtro;
  final List<Votacion> votaciones;
  final String? mensaje;

  VotacionesState copyWith({
    VotacionesStatus? status,
    String? filtro,
    List<Votacion>? votaciones,
    String? mensaje,
    bool limpiarMensaje = false,
  }) {
    return VotacionesState(
      status: status ?? this.status,
      filtro: filtro ?? this.filtro,
      votaciones: votaciones ?? this.votaciones,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [status, filtro, votaciones, mensaje];
}

class VotacionesBloc extends Bloc<VotacionesEvent, VotacionesState> {
  VotacionesBloc({
    required ListarVotacionesUseCase listar,
    required CrearVotacionUseCase crear,
    required EmitirVotoUseCase votar,
  }) : _listar = listar,
       _crear = crear,
       _votar = votar,
       super(const VotacionesState()) {
    on<VotacionesSolicitadas>(_onSolicitadas);
    on<VotoEmitido>(_onVotoEmitido);
    on<VotacionCreada>(_onVotacionCreada);
    on<VotacionesLimpiadas>(_onLimpiadas);
  }

  final ListarVotacionesUseCase _listar;
  final CrearVotacionUseCase _crear;
  final EmitirVotoUseCase _votar;

  Future<void> _onSolicitadas(
    VotacionesSolicitadas event,
    Emitter<VotacionesState> emit,
  ) async {
    emit(
      state.copyWith(
        status: VotacionesStatus.cargando,
        filtro: event.filtro,
        limpiarMensaje: true,
      ),
    );

    final result = await _listar.execute(event.filtro);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: VotacionesStatus.error,
          mensaje: failure.message,
        ),
      ),
      (votaciones) => emit(
        state.copyWith(
          status: VotacionesStatus.cargado,
          votaciones: votaciones,
          limpiarMensaje: true,
        ),
      ),
    );
  }

  Future<void> _onVotoEmitido(
    VotoEmitido event,
    Emitter<VotacionesState> emit,
  ) async {
    emit(
      state.copyWith(status: VotacionesStatus.guardando, limpiarMensaje: true),
    );

    final result = await _votar.execute(
      votacionId: event.votacionId,
      opcionId: event.opcionId,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: VotacionesStatus.error,
          mensaje: failure.message,
        ),
      ),
      (actualizada) => emit(
        state.copyWith(
          status: VotacionesStatus.cargado,
          votaciones: [
            for (final votacion in state.votaciones)
              votacion.id == actualizada.id ? actualizada : votacion,
          ],
          limpiarMensaje: true,
        ),
      ),
    );
  }

  Future<void> _onVotacionCreada(
    VotacionCreada event,
    Emitter<VotacionesState> emit,
  ) async {
    emit(
      state.copyWith(status: VotacionesStatus.guardando, limpiarMensaje: true),
    );

    final creada = await _crear.execute(
      titulo: event.titulo,
      descripcion: event.descripcion,
      fechaInicio: event.fechaInicio,
      fechaFin: event.fechaFin,
      opciones: event.opciones,
    );

    await creada.fold(
      (failure) async => emit(
        state.copyWith(
          status: VotacionesStatus.error,
          mensaje: failure.message,
        ),
      ),
      (_) async {
        final result = await _listar.execute(state.filtro);

        result.fold(
          (failure) => emit(
            state.copyWith(
              status: VotacionesStatus.error,
              mensaje: failure.message,
            ),
          ),
          (votaciones) => emit(
            state.copyWith(
              status: VotacionesStatus.cargado,
              votaciones: votaciones,
              limpiarMensaje: true,
            ),
          ),
        );
      },
    );
  }

  void _onLimpiadas(VotacionesLimpiadas event, Emitter<VotacionesState> emit) {
    emit(const VotacionesState());
  }
}
