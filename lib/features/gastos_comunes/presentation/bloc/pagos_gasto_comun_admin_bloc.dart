// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/pago_gasto_comun.dart';
import '../../domain/usecases/listar_pagos_gasto_comun_usecase.dart';

sealed class PagosGastoComunAdminEvent {
  const PagosGastoComunAdminEvent();
}

final class PagosGastoSolicitados extends PagosGastoComunAdminEvent {
  const PagosGastoSolicitados();
}

final class MensajePagosConsumido extends PagosGastoComunAdminEvent {
  const MensajePagosConsumido();
}

enum PagosGastoComunAdminStatus { inicial, cargando, cargado, error }

class PagosGastoComunAdminState extends Equatable {
  const PagosGastoComunAdminState({
    this.status = PagosGastoComunAdminStatus.inicial,
    this.pagos = const [],
    this.mensaje,
  });

  final PagosGastoComunAdminStatus status;
  final List<PagoGastoComun> pagos;
  final String? mensaje;

  bool get cargando => status == PagosGastoComunAdminStatus.cargando;
  bool get tieneError => status == PagosGastoComunAdminStatus.error;

  int get totalAprobado => pagos
      .where((pago) => pago.aprobado)
      .fold(0, (total, pago) => total + pago.monto);

  PagosGastoComunAdminState copyWith({
    PagosGastoComunAdminStatus? status,
    List<PagoGastoComun>? pagos,
    String? mensaje,
    bool limpiarMensaje = false,
  }) {
    return PagosGastoComunAdminState(
      status: status ?? this.status,
      pagos: pagos ?? this.pagos,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [status, pagos, mensaje];
}

class PagosGastoComunAdminBloc
    extends Bloc<PagosGastoComunAdminEvent, PagosGastoComunAdminState> {
  PagosGastoComunAdminBloc({required ListarPagosGastoComunUseCase listarPagos})
    : _listarPagos = listarPagos,
      super(const PagosGastoComunAdminState()) {
    on<PagosGastoSolicitados>(_onSolicitados);
    on<MensajePagosConsumido>(
      (_, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ListarPagosGastoComunUseCase _listarPagos;

  Future<void> _onSolicitados(
    PagosGastoSolicitados event,
    Emitter<PagosGastoComunAdminState> emit,
  ) async {
    emit(state.copyWith(status: PagosGastoComunAdminStatus.cargando));

    final resultado = await _listarPagos.execute();

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: PagosGastoComunAdminStatus.error,
          mensaje: failure.message,
        ),
      ),
      (pagos) => emit(
        state.copyWith(
          status: PagosGastoComunAdminStatus.cargado,
          pagos: pagos,
        ),
      ),
    );
  }
}
