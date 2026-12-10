// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/metricas_gasto_comun.dart';
import '../../domain/usecases/obtener_metricas_gasto_comun_usecase.dart';

sealed class MetricasGastoComunEvent {
  const MetricasGastoComunEvent();
}

final class MetricasSolicitadas extends MetricasGastoComunEvent {
  const MetricasSolicitadas({this.periodo});

  final String? periodo;
}

final class PeriodoMetricaCambiado extends MetricasGastoComunEvent {
  const PeriodoMetricaCambiado(this.periodo);

  final String periodo;
}

/// Se emite tras generar las boletas de un periodo: muestra ese periodo y
/// libera cualquier selección manual previa para seguir al más reciente.
final class PeriodoMetricaGenerado extends MetricasGastoComunEvent {
  const PeriodoMetricaGenerado(this.periodo);

  final String periodo;
}

final class MensajeMetricasConsumido extends MetricasGastoComunEvent {
  const MensajeMetricasConsumido();
}

enum MetricasGastoComunStatus { inicial, cargando, cargado, error }

class MetricasGastoComunState extends Equatable {
  const MetricasGastoComunState({
    this.status = MetricasGastoComunStatus.inicial,
    this.metricas,
    this.mensaje,
    this.periodoFijado,
  });

  final MetricasGastoComunStatus status;
  final MetricasGastoComun? metricas;
  final String? mensaje;

  /// Periodo elegido manualmente en el selector. Si es nulo, las recargas
  /// siguen al periodo más reciente que devuelve el backend.
  final String? periodoFijado;

  bool get cargando => status == MetricasGastoComunStatus.cargando;
  bool get tieneError => status == MetricasGastoComunStatus.error;

  MetricasGastoComunState copyWith({
    MetricasGastoComunStatus? status,
    MetricasGastoComun? metricas,
    String? mensaje,
    bool limpiarMensaje = false,
    String? periodoFijado,
    bool liberarPeriodo = false,
  }) {
    return MetricasGastoComunState(
      status: status ?? this.status,
      metricas: metricas ?? this.metricas,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
      periodoFijado: liberarPeriodo
          ? null
          : (periodoFijado ?? this.periodoFijado),
    );
  }

  @override
  List<Object?> get props => [status, metricas, mensaje, periodoFijado];
}

class MetricasGastoComunBloc
    extends Bloc<MetricasGastoComunEvent, MetricasGastoComunState> {
  MetricasGastoComunBloc({
    required ObtenerMetricasGastoComunUseCase obtenerMetricas,
  }) : _obtenerMetricas = obtenerMetricas,
       super(const MetricasGastoComunState()) {
    on<MetricasSolicitadas>(_onSolicitadas);
    on<PeriodoMetricaCambiado>(_onPeriodoCambiado);
    on<PeriodoMetricaGenerado>(_onPeriodoGenerado);
    on<MensajeMetricasConsumido>(
      (_, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ObtenerMetricasGastoComunUseCase _obtenerMetricas;

  Future<void> _onSolicitadas(
    MetricasSolicitadas event,
    Emitter<MetricasGastoComunState> emit,
  ) async {
    final periodo = event.periodo ?? state.periodoFijado;
    await _cargar(periodo, emit);
  }

  Future<void> _onPeriodoCambiado(
    PeriodoMetricaCambiado event,
    Emitter<MetricasGastoComunState> emit,
  ) async {
    emit(state.copyWith(periodoFijado: event.periodo));
    await _cargar(event.periodo, emit);
  }

  Future<void> _onPeriodoGenerado(
    PeriodoMetricaGenerado event,
    Emitter<MetricasGastoComunState> emit,
  ) async {
    emit(state.copyWith(liberarPeriodo: true));
    await _cargar(event.periodo, emit);
  }

  Future<void> _cargar(
    String? periodo,
    Emitter<MetricasGastoComunState> emit,
  ) async {
    emit(state.copyWith(status: MetricasGastoComunStatus.cargando));

    final resultado = await _obtenerMetricas.execute(periodo: periodo);

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: MetricasGastoComunStatus.error,
          mensaje: failure.message,
        ),
      ),
      (metricas) => emit(
        state.copyWith(
          status: MetricasGastoComunStatus.cargado,
          metricas: metricas,
        ),
      ),
    );
  }
}
