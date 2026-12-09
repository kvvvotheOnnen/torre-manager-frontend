// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/multa_unidad.dart';
import '../../domain/entities/unidad_multa.dart';
import '../../domain/usecases/crear_multa_gasto_comun_usecase.dart';
import '../../domain/usecases/eliminar_multa_gasto_comun_usecase.dart';
import '../../domain/usecases/listar_historial_multas_gasto_comun_usecase.dart';
import '../../domain/usecases/listar_multas_gasto_comun_usecase.dart';
import '../../domain/usecases/listar_unidades_multa_usecase.dart';

sealed class MultasGastoComunEvent {
  const MultasGastoComunEvent();
}

final class MultasSolicitadas extends MultasGastoComunEvent {
  const MultasSolicitadas();
}

final class HistorialMultasSolicitado extends MultasGastoComunEvent {
  const HistorialMultasSolicitado();
}

final class MultaCreada extends MultasGastoComunEvent {
  const MultaCreada({
    required this.unidadPrincipalId,
    required this.monto,
    required this.motivo,
  });

  final String unidadPrincipalId;
  final int monto;
  final String motivo;
}

final class MultaEliminada extends MultasGastoComunEvent {
  const MultaEliminada(this.multaId);

  final String multaId;
}

final class MensajeMultasConsumido extends MultasGastoComunEvent {
  const MensajeMultasConsumido();
}

enum MultasGastoComunStatus { inicial, cargando, cargado, error }

class MultasGastoComunState extends Equatable {
  const MultasGastoComunState({
    this.status = MultasGastoComunStatus.inicial,
    this.multas = const [],
    this.historial = const [],
    this.unidades = const [],
    this.guardando = false,
    this.cargandoHistorial = false,
    this.mensaje,
  });

  final MultasGastoComunStatus status;
  final List<MultaUnidad> multas;
  final List<MultaUnidad> historial;
  final List<UnidadMulta> unidades;
  final bool guardando;
  final bool cargandoHistorial;
  final String? mensaje;

  bool get cargando => status == MultasGastoComunStatus.cargando;
  bool get tieneError => status == MultasGastoComunStatus.error;

  MultasGastoComunState copyWith({
    MultasGastoComunStatus? status,
    List<MultaUnidad>? multas,
    List<MultaUnidad>? historial,
    List<UnidadMulta>? unidades,
    bool? guardando,
    bool? cargandoHistorial,
    String? mensaje,
    bool limpiarMensaje = false,
  }) {
    return MultasGastoComunState(
      status: status ?? this.status,
      multas: multas ?? this.multas,
      historial: historial ?? this.historial,
      unidades: unidades ?? this.unidades,
      guardando: guardando ?? this.guardando,
      cargandoHistorial: cargandoHistorial ?? this.cargandoHistorial,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [
    status,
    multas,
    historial,
    unidades,
    guardando,
    cargandoHistorial,
    mensaje,
  ];
}

class MultasGastoComunBloc
    extends Bloc<MultasGastoComunEvent, MultasGastoComunState> {
  MultasGastoComunBloc({
    required ListarMultasGastoComunUseCase listarMultas,
    required ListarHistorialMultasGastoComunUseCase listarHistorial,
    required ListarUnidadesMultaUseCase listarUnidades,
    required CrearMultaGastoComunUseCase crearMulta,
    required EliminarMultaGastoComunUseCase eliminarMulta,
  }) : _listarMultas = listarMultas,
       _listarHistorial = listarHistorial,
       _listarUnidades = listarUnidades,
       _crearMulta = crearMulta,
       _eliminarMulta = eliminarMulta,
       super(const MultasGastoComunState()) {
    on<MultasSolicitadas>(_onSolicitadas);
    on<HistorialMultasSolicitado>(_onHistorialSolicitado);
    on<MultaCreada>(_onMultaCreada);
    on<MultaEliminada>(_onMultaEliminada);
    on<MensajeMultasConsumido>(
      (_, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ListarMultasGastoComunUseCase _listarMultas;
  final ListarHistorialMultasGastoComunUseCase _listarHistorial;
  final ListarUnidadesMultaUseCase _listarUnidades;
  final CrearMultaGastoComunUseCase _crearMulta;
  final EliminarMultaGastoComunUseCase _eliminarMulta;

  Future<void> _onSolicitadas(
    MultasSolicitadas event,
    Emitter<MultasGastoComunState> emit,
  ) async {
    emit(state.copyWith(status: MultasGastoComunStatus.cargando));

    final resultado = await _listarMultas.execute();
    final unidadesResultado = await _listarUnidades.execute();

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: MultasGastoComunStatus.error,
          mensaje: failure.message,
        ),
      ),
      (multas) => emit(
        state.copyWith(
          status: MultasGastoComunStatus.cargado,
          multas: multas,
          unidades: unidadesResultado.getOrElse((_) => state.unidades),
        ),
      ),
    );
  }

  Future<void> _onHistorialSolicitado(
    HistorialMultasSolicitado event,
    Emitter<MultasGastoComunState> emit,
  ) async {
    emit(state.copyWith(cargandoHistorial: true));
    final resultado = await _listarHistorial.execute();

    resultado.fold(
      (failure) => emit(
        state.copyWith(cargandoHistorial: false, mensaje: failure.message),
      ),
      (historial) => emit(
        state.copyWith(cargandoHistorial: false, historial: historial),
      ),
    );
  }

  Future<void> _onMultaCreada(
    MultaCreada event,
    Emitter<MultasGastoComunState> emit,
  ) async {
    emit(state.copyWith(guardando: true, limpiarMensaje: true));

    final resultado = await _crearMulta.execute(
      unidadPrincipalId: event.unidadPrincipalId,
      monto: event.monto,
      motivo: event.motivo,
    );

    await resultado.fold(
      (failure) async => emit(
        state.copyWith(guardando: false, mensaje: failure.message),
      ),
      (_) async {
        emit(
          state.copyWith(
            guardando: false,
            mensaje: 'Multa registrada correctamente.',
          ),
        );
        add(const MultasSolicitadas());
        add(const HistorialMultasSolicitado());
      },
    );
  }

  Future<void> _onMultaEliminada(
    MultaEliminada event,
    Emitter<MultasGastoComunState> emit,
  ) async {
    emit(state.copyWith(guardando: true, limpiarMensaje: true));

    final resultado = await _eliminarMulta.execute(event.multaId);

    await resultado.fold(
      (failure) async => emit(
        state.copyWith(guardando: false, mensaje: failure.message),
      ),
      (_) async {
        emit(
          state.copyWith(
            guardando: false,
            mensaje: 'Multa eliminada correctamente.',
          ),
        );
        add(const MultasSolicitadas());
        add(const HistorialMultasSolicitado());
      },
    );
  }
}
