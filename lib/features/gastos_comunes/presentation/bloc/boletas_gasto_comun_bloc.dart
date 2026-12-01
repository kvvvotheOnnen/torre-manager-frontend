// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/boleta_gasto_comun.dart';
import '../../domain/usecases/listar_boletas_gasto_comun_usecase.dart';

sealed class BoletasGastoComunEvent {
  const BoletasGastoComunEvent();
}

final class BoletasSolicitadas extends BoletasGastoComunEvent {
  const BoletasSolicitadas();
}

final class MensajeBoletasConsumido extends BoletasGastoComunEvent {
  const MensajeBoletasConsumido();
}

enum BoletasGastoComunStatus { inicial, cargando, cargado, error }

class BoletasGastoComunState extends Equatable {
  const BoletasGastoComunState({
    this.status = BoletasGastoComunStatus.inicial,
    this.boletas = const [],
    this.mensaje,
  });

  final BoletasGastoComunStatus status;
  final List<BoletaGastoComun> boletas;
  final String? mensaje;

  bool get cargando => status == BoletasGastoComunStatus.cargando;
  bool get tieneError => status == BoletasGastoComunStatus.error;

  BoletasGastoComunState copyWith({
    BoletasGastoComunStatus? status,
    List<BoletaGastoComun>? boletas,
    String? mensaje,
    bool limpiarMensaje = false,
  }) {
    return BoletasGastoComunState(
      status: status ?? this.status,
      boletas: boletas ?? this.boletas,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [status, boletas, mensaje];
}

class BoletasGastoComunBloc
    extends Bloc<BoletasGastoComunEvent, BoletasGastoComunState> {
  BoletasGastoComunBloc({
    required ListarBoletasGastoComunUseCase listarBoletas,
  }) : _listarBoletas = listarBoletas,
       super(const BoletasGastoComunState()) {
    on<BoletasSolicitadas>(_onSolicitadas);
    on<MensajeBoletasConsumido>(
      (_, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ListarBoletasGastoComunUseCase _listarBoletas;

  Future<void> _onSolicitadas(
    BoletasSolicitadas event,
    Emitter<BoletasGastoComunState> emit,
  ) async {
    emit(state.copyWith(status: BoletasGastoComunStatus.cargando));

    final resultado = await _listarBoletas.execute();

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: BoletasGastoComunStatus.error,
          mensaje: failure.message,
        ),
      ),
      (boletas) => emit(
        state.copyWith(
          status: BoletasGastoComunStatus.cargado,
          boletas: boletas,
        ),
      ),
    );
  }
}
