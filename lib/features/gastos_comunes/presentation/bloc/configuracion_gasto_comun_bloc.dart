// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cambio_gasto_comun.dart';
import '../../domain/entities/configuracion_gasto_comun.dart';
import '../../domain/entities/periodo_gasto_comun.dart';
import '../../domain/usecases/generar_boletas_gasto_comun_usecase.dart';
import '../../domain/usecases/guardar_configuracion_gasto_comun_usecase.dart';
import '../../domain/usecases/guardar_periodo_gasto_comun_usecase.dart';
import '../../domain/usecases/listar_historial_gasto_comun_usecase.dart';
import '../../domain/usecases/obtener_configuracion_gasto_comun_usecase.dart';
import '../../domain/usecases/obtener_periodo_gasto_comun_usecase.dart';

sealed class ConfiguracionGastoComunEvent {
  const ConfiguracionGastoComunEvent();
}

final class ConfiguracionSolicitada extends ConfiguracionGastoComunEvent {
  const ConfiguracionSolicitada();
}

final class PeriodoSolicitado extends ConfiguracionGastoComunEvent {
  const PeriodoSolicitado(this.periodo);

  final String periodo;
}

final class ConfiguracionGuardada extends ConfiguracionGastoComunEvent {
  const ConfiguracionGuardada({
    required this.diaGeneracion,
    this.diaCorte = 27,
    required this.tasaFondoReserva,
    required this.tasaInteresMora,
    required this.tarifaM3AguaCaliente,
    required this.tarifas,
  });

  final int diaGeneracion;
  final int diaCorte;
  final double tasaFondoReserva;
  final double tasaInteresMora;
  final double tarifaM3AguaCaliente;
  final List<({String? clasificacionId, double alicuota})> tarifas;
}

final class PeriodoGuardado extends ConfiguracionGastoComunEvent {
  const PeriodoGuardado({
    required this.periodo,
    required this.totalGastosOrdinarios,
    required this.totalGastosExtraordinarios,
  });

  final String periodo;
  final int totalGastosOrdinarios;
  final int totalGastosExtraordinarios;
}

final class GeneracionSolicitada extends ConfiguracionGastoComunEvent {
  const GeneracionSolicitada(this.periodo);

  final String periodo;
}

final class HistorialSolicitado extends ConfiguracionGastoComunEvent {
  const HistorialSolicitado();
}

final class MensajeConfiguracionConsumido extends ConfiguracionGastoComunEvent {
  const MensajeConfiguracionConsumido();
}

enum ConfiguracionGastoComunStatus { inicial, cargando, cargado, error }

class ConfiguracionGastoComunState extends Equatable {
  const ConfiguracionGastoComunState({
    this.status = ConfiguracionGastoComunStatus.inicial,
    this.configuracion,
    this.periodo,
    this.historial = const [],
    this.cargandoPeriodo = false,
    this.cargandoHistorial = false,
    this.guardando = false,
    this.generando = false,
    this.generacionesExitosas = 0,
    this.mensaje,
  });

  final ConfiguracionGastoComunStatus status;
  final ConfiguracionGastoComun? configuracion;
  final PeriodoGastoComun? periodo;
  final List<CambioGastoComun> historial;
  final bool cargandoPeriodo;
  final bool cargandoHistorial;
  final bool guardando;
  final bool generando;

  /// Se incrementa con cada generación de boletas exitosa. Permite a otros
  /// blocs (métricas) reaccionar a un periodo recién generado.
  final int generacionesExitosas;
  final String? mensaje;

  ConfiguracionGastoComunState copyWith({
    ConfiguracionGastoComunStatus? status,
    ConfiguracionGastoComun? configuracion,
    PeriodoGastoComun? periodo,
    List<CambioGastoComun>? historial,
    bool? cargandoPeriodo,
    bool? cargandoHistorial,
    bool? guardando,
    bool? generando,
    int? generacionesExitosas,
    String? mensaje,
    bool limpiarMensaje = false,
  }) {
    return ConfiguracionGastoComunState(
      status: status ?? this.status,
      configuracion: configuracion ?? this.configuracion,
      periodo: periodo ?? this.periodo,
      historial: historial ?? this.historial,
      cargandoPeriodo: cargandoPeriodo ?? this.cargandoPeriodo,
      cargandoHistorial: cargandoHistorial ?? this.cargandoHistorial,
      guardando: guardando ?? this.guardando,
      generando: generando ?? this.generando,
      generacionesExitosas: generacionesExitosas ?? this.generacionesExitosas,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [
    status,
    configuracion,
    periodo,
    historial,
    cargandoPeriodo,
    cargandoHistorial,
    guardando,
    generando,
    generacionesExitosas,
    mensaje,
  ];
}

class ConfiguracionGastoComunBloc
    extends Bloc<ConfiguracionGastoComunEvent, ConfiguracionGastoComunState> {
  ConfiguracionGastoComunBloc({
    required ObtenerConfiguracionGastoComunUseCase obtenerConfiguracion,
    required GuardarConfiguracionGastoComunUseCase guardarConfiguracion,
    required ObtenerPeriodoGastoComunUseCase obtenerPeriodo,
    required GuardarPeriodoGastoComunUseCase guardarPeriodo,
    required GenerarBoletasGastoComunUseCase generarBoletas,
    required ListarHistorialGastoComunUseCase listarHistorial,
  }) : _obtenerConfiguracion = obtenerConfiguracion,
       _guardarConfiguracion = guardarConfiguracion,
       _obtenerPeriodo = obtenerPeriodo,
       _guardarPeriodo = guardarPeriodo,
       _generarBoletas = generarBoletas,
       _listarHistorial = listarHistorial,
       super(const ConfiguracionGastoComunState()) {
    on<ConfiguracionSolicitada>(_onConfiguracionSolicitada);
    on<PeriodoSolicitado>(_onPeriodoSolicitado);
    on<ConfiguracionGuardada>(_onConfiguracionGuardada);
    on<PeriodoGuardado>(_onPeriodoGuardado);
    on<GeneracionSolicitada>(_onGeneracionSolicitada);
    on<HistorialSolicitado>(_onHistorialSolicitado);
    on<MensajeConfiguracionConsumido>(
      (_, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ObtenerConfiguracionGastoComunUseCase _obtenerConfiguracion;
  final GuardarConfiguracionGastoComunUseCase _guardarConfiguracion;
  final ObtenerPeriodoGastoComunUseCase _obtenerPeriodo;
  final GuardarPeriodoGastoComunUseCase _guardarPeriodo;
  final GenerarBoletasGastoComunUseCase _generarBoletas;
  final ListarHistorialGastoComunUseCase _listarHistorial;

  Future<void> _onConfiguracionSolicitada(
    ConfiguracionSolicitada event,
    Emitter<ConfiguracionGastoComunState> emit,
  ) async {
    emit(state.copyWith(status: ConfiguracionGastoComunStatus.cargando));

    final resultado = await _obtenerConfiguracion.execute();

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: ConfiguracionGastoComunStatus.error,
          mensaje: failure.message,
        ),
      ),
      (configuracion) => emit(
        state.copyWith(
          status: ConfiguracionGastoComunStatus.cargado,
          configuracion: configuracion,
        ),
      ),
    );
  }

  Future<void> _onPeriodoSolicitado(
    PeriodoSolicitado event,
    Emitter<ConfiguracionGastoComunState> emit,
  ) async {
    emit(state.copyWith(cargandoPeriodo: true));

    final resultado = await _obtenerPeriodo.execute(event.periodo);

    resultado.fold(
      (failure) => emit(
        state.copyWith(cargandoPeriodo: false, mensaje: failure.message),
      ),
      (periodo) =>
          emit(state.copyWith(cargandoPeriodo: false, periodo: periodo)),
    );
  }

  Future<void> _onConfiguracionGuardada(
    ConfiguracionGuardada event,
    Emitter<ConfiguracionGastoComunState> emit,
  ) async {
    emit(state.copyWith(guardando: true, limpiarMensaje: true));

    final resultado = await _guardarConfiguracion.execute(
      diaGeneracion: event.diaGeneracion,
      diaCorte: event.diaCorte,
      tasaFondoReserva: event.tasaFondoReserva,
      tasaInteresMora: event.tasaInteresMora,
      tarifaM3AguaCaliente: event.tarifaM3AguaCaliente,
      tarifas: event.tarifas,
    );

    resultado.fold(
      (failure) =>
          emit(state.copyWith(guardando: false, mensaje: failure.message)),
      (configuracion) => emit(
        state.copyWith(
          guardando: false,
          configuracion: configuracion,
          mensaje: 'Configuración guardada.',
        ),
      ),
    );
  }

  Future<void> _onPeriodoGuardado(
    PeriodoGuardado event,
    Emitter<ConfiguracionGastoComunState> emit,
  ) async {
    emit(state.copyWith(guardando: true, limpiarMensaje: true));

    final resultado = await _guardarPeriodo.execute(
      event.periodo,
      totalGastosOrdinarios: event.totalGastosOrdinarios,
      totalGastosExtraordinarios: event.totalGastosExtraordinarios,
    );

    resultado.fold(
      (failure) =>
          emit(state.copyWith(guardando: false, mensaje: failure.message)),
      (periodo) => emit(
        state.copyWith(
          guardando: false,
          periodo: periodo,
          mensaje: 'Totales del período guardados.',
        ),
      ),
    );
  }

  Future<void> _onGeneracionSolicitada(
    GeneracionSolicitada event,
    Emitter<ConfiguracionGastoComunState> emit,
  ) async {
    emit(state.copyWith(generando: true, limpiarMensaje: true));

    final resultado = await _generarBoletas.execute(event.periodo);

    resultado.fold(
      (failure) =>
          emit(state.copyWith(generando: false, mensaje: failure.message)),
      (periodo) => emit(
        state.copyWith(
          generando: false,
          periodo: periodo,
          generacionesExitosas: state.generacionesExitosas + 1,
          mensaje: 'Boletas generadas correctamente.',
        ),
      ),
    );
  }

  Future<void> _onHistorialSolicitado(
    HistorialSolicitado event,
    Emitter<ConfiguracionGastoComunState> emit,
  ) async {
    emit(state.copyWith(cargandoHistorial: true));

    final resultado = await _listarHistorial.execute();

    resultado.fold(
      (failure) => emit(
        state.copyWith(cargandoHistorial: false, mensaje: failure.message),
      ),
      (historial) =>
          emit(state.copyWith(cargandoHistorial: false, historial: historial)),
    );
  }
}
