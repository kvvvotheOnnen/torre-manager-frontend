// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/boleta_gasto_comun.dart';
import '../../domain/entities/estado_cuenta_gasto_comun.dart';
import '../../domain/entities/pago_gasto_comun.dart';
import '../../domain/usecases/iniciar_pago_gasto_comun_usecase.dart';
import '../../domain/usecases/obtener_estado_cuenta_gasto_comun_usecase.dart';

sealed class BoletasGastoComunEvent {
  const BoletasGastoComunEvent();
}

final class BoletasSolicitadas extends BoletasGastoComunEvent {
  const BoletasSolicitadas();
}

final class PagoSolicitado extends BoletasGastoComunEvent {
  const PagoSolicitado(this.boletaId, {this.incluirMultas = false});

  final String boletaId;
  final bool incluirMultas;
}

final class PagoRedireccionConsumida extends BoletasGastoComunEvent {
  const PagoRedireccionConsumida();
}

final class MensajeBoletasConsumido extends BoletasGastoComunEvent {
  const MensajeBoletasConsumido();
}

enum BoletasGastoComunStatus { inicial, cargando, cargado, error }

class BoletasGastoComunState extends Equatable {
  const BoletasGastoComunState({
    this.status = BoletasGastoComunStatus.inicial,
    this.estadoCuenta,
    this.pagando = false,
    this.pagandoBoletaId,
    this.redirectUrl,
    this.mensaje,
  });

  final BoletasGastoComunStatus status;
  final EstadoCuentaGastoComun? estadoCuenta;
  final bool pagando;
  final String? pagandoBoletaId;
  final String? redirectUrl;
  final String? mensaje;

  List<BoletaGastoComun> get boletas => estadoCuenta?.boletas ?? const [];
  List<PagoGastoComun> get pagos => estadoCuenta?.pagos ?? const [];

  bool get cargando => status == BoletasGastoComunStatus.cargando;
  bool get tieneError => status == BoletasGastoComunStatus.error;

  BoletasGastoComunState copyWith({
    BoletasGastoComunStatus? status,
    EstadoCuentaGastoComun? estadoCuenta,
    bool? pagando,
    String? pagandoBoletaId,
    String? redirectUrl,
    String? mensaje,
    bool limpiarRedirect = false,
    bool limpiarPagandoBoleta = false,
    bool limpiarMensaje = false,
  }) {
    return BoletasGastoComunState(
      status: status ?? this.status,
      estadoCuenta: estadoCuenta ?? this.estadoCuenta,
      pagando: pagando ?? this.pagando,
      pagandoBoletaId: limpiarPagandoBoleta
          ? null
          : (pagandoBoletaId ?? this.pagandoBoletaId),
      redirectUrl: limpiarRedirect ? null : (redirectUrl ?? this.redirectUrl),
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [
    status,
    estadoCuenta,
    pagando,
    pagandoBoletaId,
    redirectUrl,
    mensaje,
  ];
}

class BoletasGastoComunBloc
    extends Bloc<BoletasGastoComunEvent, BoletasGastoComunState> {
  BoletasGastoComunBloc({
    required ObtenerEstadoCuentaGastoComunUseCase obtenerEstadoCuenta,
    required IniciarPagoGastoComunUseCase iniciarPago,
  }) : _obtenerEstadoCuenta = obtenerEstadoCuenta,
       _iniciarPago = iniciarPago,
       super(const BoletasGastoComunState()) {
    on<BoletasSolicitadas>(_onSolicitadas);
    on<PagoSolicitado>(_onPagoSolicitado);
    on<PagoRedireccionConsumida>(
      (_, emit) => emit(state.copyWith(limpiarRedirect: true)),
    );
    on<MensajeBoletasConsumido>(
      (_, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ObtenerEstadoCuentaGastoComunUseCase _obtenerEstadoCuenta;
  final IniciarPagoGastoComunUseCase _iniciarPago;

  Future<void> _onSolicitadas(
    BoletasSolicitadas event,
    Emitter<BoletasGastoComunState> emit,
  ) async {
    emit(state.copyWith(status: BoletasGastoComunStatus.cargando));

    final resultado = await _obtenerEstadoCuenta.execute();

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: BoletasGastoComunStatus.error,
          mensaje: failure.message,
        ),
      ),
      (estadoCuenta) => emit(
        state.copyWith(
          status: BoletasGastoComunStatus.cargado,
          estadoCuenta: estadoCuenta,
        ),
      ),
    );
  }

  Future<void> _onPagoSolicitado(
    PagoSolicitado event,
    Emitter<BoletasGastoComunState> emit,
  ) async {
    emit(
      state.copyWith(
        pagando: true,
        pagandoBoletaId: event.boletaId,
        limpiarRedirect: true,
        limpiarMensaje: true,
      ),
    );

    final resultado = await _iniciarPago.execute(
      event.boletaId,
      incluirMultas: event.incluirMultas,
    );

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          pagando: false,
          limpiarPagandoBoleta: true,
          mensaje: failure.message,
        ),
      ),
      (pago) => emit(
        state.copyWith(
          pagando: false,
          limpiarPagandoBoleta: true,
          redirectUrl: pago.redirectUrl,
        ),
      ),
    );
  }
}
