// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/resumen_dashboard_residente.dart';
import '../../domain/usecases/obtener_resumen_dashboard_residente_usecase.dart';

sealed class ResumenResidenteEvent extends Equatable {
  const ResumenResidenteEvent();

  @override
  List<Object?> get props => [];
}

final class ResumenResidenteSolicitado extends ResumenResidenteEvent {
  const ResumenResidenteSolicitado();
}

final class ResumenResidenteRefrescado extends ResumenResidenteEvent {
  const ResumenResidenteRefrescado();
}

final class ResumenResidenteLimpiado extends ResumenResidenteEvent {
  const ResumenResidenteLimpiado();
}

enum ResumenResidenteStatus { inicial, cargando, cargado, error }

class ResumenResidenteState extends Equatable {
  const ResumenResidenteState({
    this.status = ResumenResidenteStatus.inicial,
    this.resumen,
    this.mensaje,
  });

  final ResumenResidenteStatus status;
  final ResumenDashboardResidente? resumen;
  final String? mensaje;

  bool get cargando => status == ResumenResidenteStatus.cargando;
  bool get tieneError => status == ResumenResidenteStatus.error;
  bool get tieneDatos => resumen?.tieneDatos == true;

  ResumenResidenteState copyWith({
    ResumenResidenteStatus? status,
    ResumenDashboardResidente? resumen,
    String? mensaje,
    bool limpiarMensaje = false,
  }) {
    return ResumenResidenteState(
      status: status ?? this.status,
      resumen: resumen ?? this.resumen,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [status, resumen, mensaje];
}

class ResumenResidenteBloc
    extends Bloc<ResumenResidenteEvent, ResumenResidenteState> {
  ResumenResidenteBloc({
    required ObtenerResumenDashboardResidenteUseCase obtenerResumen,
  }) : _obtenerResumen = obtenerResumen,
       super(const ResumenResidenteState()) {
    on<ResumenResidenteSolicitado>(_onSolicitado);
    on<ResumenResidenteRefrescado>(_onRefrescado);
    on<ResumenResidenteLimpiado>(_onLimpiado);
  }

  final ObtenerResumenDashboardResidenteUseCase _obtenerResumen;

  Future<void> _onSolicitado(
    ResumenResidenteSolicitado event,
    Emitter<ResumenResidenteState> emit,
  ) async {
    if (state.status == ResumenResidenteStatus.cargado) {
      await _recargarEnSegundoPlano(emit);
      return;
    }

    await _cargar(emit);
  }

  /// Recarga sin mostrar el estado de carga: conserva el resumen visible y
  /// solo lo reemplaza si la respuesta es exitosa.
  Future<void> _recargarEnSegundoPlano(
    Emitter<ResumenResidenteState> emit,
  ) async {
    final resultado = await _obtenerResumen();

    resultado.fold(
      (_) {},
      (resumen) => emit(
        state.copyWith(
          status: ResumenResidenteStatus.cargado,
          resumen: resumen,
        ),
      ),
    );
  }

  Future<void> _onRefrescado(
    ResumenResidenteRefrescado event,
    Emitter<ResumenResidenteState> emit,
  ) async {
    await _cargar(emit);
  }

  void _onLimpiado(
    ResumenResidenteLimpiado event,
    Emitter<ResumenResidenteState> emit,
  ) {
    emit(const ResumenResidenteState());
  }

  Future<void> _cargar(Emitter<ResumenResidenteState> emit) async {
    emit(
      state.copyWith(
        status: ResumenResidenteStatus.cargando,
        limpiarMensaje: true,
      ),
    );

    final resultado = await _obtenerResumen();

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: ResumenResidenteStatus.error,
          mensaje: failure.message,
        ),
      ),
      (resumen) => emit(
        state.copyWith(
          status: ResumenResidenteStatus.cargado,
          resumen: resumen,
        ),
      ),
    );
  }
}
