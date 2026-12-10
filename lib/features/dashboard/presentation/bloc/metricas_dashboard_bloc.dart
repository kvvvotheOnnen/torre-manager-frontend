// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/metricas_operativas_dashboard.dart';
import '../../domain/usecases/obtener_metricas_dashboard_usecase.dart';

sealed class MetricasDashboardEvent extends Equatable {
  const MetricasDashboardEvent();

  @override
  List<Object?> get props => [];
}

final class MetricasDashboardSolicitadas extends MetricasDashboardEvent {
  const MetricasDashboardSolicitadas();
}

final class MetricasDashboardRefrescadas extends MetricasDashboardEvent {
  const MetricasDashboardRefrescadas();
}

final class MetricasDashboardLimpiadas extends MetricasDashboardEvent {
  const MetricasDashboardLimpiadas();
}

enum MetricasDashboardStatus { inicial, cargando, cargado, error }

class MetricasDashboardState extends Equatable {
  const MetricasDashboardState({
    this.status = MetricasDashboardStatus.inicial,
    this.metricas,
    this.mensaje,
  });

  final MetricasDashboardStatus status;
  final MetricasOperativasDashboard? metricas;
  final String? mensaje;

  bool get cargando => status == MetricasDashboardStatus.cargando;
  bool get tieneError => status == MetricasDashboardStatus.error;
  bool get tieneDatos => metricas?.tieneDatos == true;

  MetricasDashboardState copyWith({
    MetricasDashboardStatus? status,
    MetricasOperativasDashboard? metricas,
    String? mensaje,
    bool limpiarMensaje = false,
  }) {
    return MetricasDashboardState(
      status: status ?? this.status,
      metricas: metricas ?? this.metricas,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [status, metricas, mensaje];
}

class MetricasDashboardBloc
    extends Bloc<MetricasDashboardEvent, MetricasDashboardState> {
  MetricasDashboardBloc({
    required ObtenerMetricasDashboardUseCase obtenerMetricas,
  }) : _obtenerMetricas = obtenerMetricas,
       super(const MetricasDashboardState()) {
    on<MetricasDashboardSolicitadas>(_onSolicitadas);
    on<MetricasDashboardRefrescadas>(_onRefrescadas);
    on<MetricasDashboardLimpiadas>(_onLimpiadas);
  }

  final ObtenerMetricasDashboardUseCase _obtenerMetricas;

  Future<void> _onSolicitadas(
    MetricasDashboardSolicitadas event,
    Emitter<MetricasDashboardState> emit,
  ) async {
    if (state.status == MetricasDashboardStatus.cargado) {
      await _recargarEnSegundoPlano(emit);
      return;
    }

    await _cargar(emit);
  }

  /// Recarga sin mostrar el estado de carga: conserva las métricas visibles
  /// y solo las reemplaza si la respuesta es exitosa. Permite reflejar
  /// periodos generados fuera de la sesión (p. ej. por el proceso diario).
  Future<void> _recargarEnSegundoPlano(
    Emitter<MetricasDashboardState> emit,
  ) async {
    final resultado = await _obtenerMetricas();

    resultado.fold(
      (_) {},
      (metricas) => emit(
        state.copyWith(
          status: MetricasDashboardStatus.cargado,
          metricas: metricas,
        ),
      ),
    );
  }

  Future<void> _onRefrescadas(
    MetricasDashboardRefrescadas event,
    Emitter<MetricasDashboardState> emit,
  ) async {
    await _cargar(emit);
  }

  void _onLimpiadas(
    MetricasDashboardLimpiadas event,
    Emitter<MetricasDashboardState> emit,
  ) {
    emit(const MetricasDashboardState());
  }

  Future<void> _cargar(Emitter<MetricasDashboardState> emit) async {
    emit(
      state.copyWith(
        status: MetricasDashboardStatus.cargando,
        limpiarMensaje: true,
      ),
    );

    final resultado = await _obtenerMetricas();

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: MetricasDashboardStatus.error,
          mensaje: failure.message,
        ),
      ),
      (metricas) => emit(
        state.copyWith(
          status: MetricasDashboardStatus.cargado,
          metricas: metricas,
        ),
      ),
    );
  }
}
