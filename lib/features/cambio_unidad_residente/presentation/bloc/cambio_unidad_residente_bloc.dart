// El constructor expone nombres legibles y asigna a campos privados.
// ignore_for_file: prefer_initializing_formals

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cambio_unidad_historial.dart';
import '../../domain/entities/ocupante_vinculado.dart';
import '../../domain/entities/residente_sin_unidad.dart';
import '../../domain/entities/unidad_con_ocupantes.dart';
import '../../domain/usecases/anexar_residente_usecase.dart';
import '../../domain/usecases/liberar_unidad_usecase.dart';
import '../../domain/usecases/listar_historial_cambio_unidad_usecase.dart';
import '../../domain/usecases/listar_ocupantes_usecase.dart';
import '../../domain/usecases/listar_residentes_sin_unidad_usecase.dart';
import '../../domain/usecases/listar_unidades_cambio_unidad_usecase.dart';
import '../../domain/usecases/mover_residente_usecase.dart';

enum CambioUnidadResidenteStatus { inicial, cargando, cargado, error }

enum SeccionCambioUnidad { mover, liberar, anexar, historial, reportesPdf }

sealed class CambioUnidadResidenteEvent {
  const CambioUnidadResidenteEvent();
}

final class CambioUnidadIniciado extends CambioUnidadResidenteEvent {
  const CambioUnidadIniciado();
}

final class CambioUnidadRefrescado extends CambioUnidadResidenteEvent {
  const CambioUnidadRefrescado();
}

final class SeccionCambioUnidadCambiada extends CambioUnidadResidenteEvent {
  const SeccionCambioUnidadCambiada(this.seccion);

  final SeccionCambioUnidad seccion;
}

final class ResidenteMovido extends CambioUnidadResidenteEvent {
  const ResidenteMovido({
    required this.vinculoId,
    required this.unidadPrincipalId,
  });

  final String vinculoId;
  final String unidadPrincipalId;
}

final class UnidadLiberada extends CambioUnidadResidenteEvent {
  const UnidadLiberada(this.unidadPrincipalId);

  final String unidadPrincipalId;
}

final class HistorialCambiosSolicitado extends CambioUnidadResidenteEvent {
  const HistorialCambiosSolicitado();
}

final class ResidentesSinUnidadSolicitados extends CambioUnidadResidenteEvent {
  const ResidentesSinUnidadSolicitados(this.email);

  final String email;
}

final class AnexarResidenteSolicitado extends CambioUnidadResidenteEvent {
  const AnexarResidenteSolicitado({
    required this.usuarioId,
    required this.unidadPrincipalId,
    required this.tipoVinculo,
  });

  final String usuarioId;
  final String unidadPrincipalId;
  final String tipoVinculo;
}

final class MensajeCambioUnidadConsumido extends CambioUnidadResidenteEvent {
  const MensajeCambioUnidadConsumido();
}

class CambioUnidadResidenteState extends Equatable {
  const CambioUnidadResidenteState({
    this.status = CambioUnidadResidenteStatus.inicial,
    this.seccion = SeccionCambioUnidad.mover,
    this.ocupantes = const [],
    this.unidades = const [],
    this.residentesSinUnidad = const [],
    this.busquedaResidentes = '',
    this.cargandoResidentes = false,
    this.errorResidentes,
    this.anexosCompletados = 0,
    this.historial = const [],
    this.cargandoHistorial = false,
    this.historialCargado = false,
    this.errorHistorial,
    this.procesando = false,
    this.mensaje,
  });

  final CambioUnidadResidenteStatus status;
  final SeccionCambioUnidad seccion;
  final List<OcupanteVinculado> ocupantes;
  final List<UnidadConOcupantes> unidades;
  final List<ResidenteSinUnidad> residentesSinUnidad;
  final String busquedaResidentes;
  final bool cargandoResidentes;
  final String? errorResidentes;
  final int anexosCompletados;
  final List<CambioUnidadHistorial> historial;
  final bool cargandoHistorial;
  final bool historialCargado;
  final String? errorHistorial;
  final bool procesando;
  final String? mensaje;

  bool get cargando => status == CambioUnidadResidenteStatus.cargando;
  bool get tieneError => status == CambioUnidadResidenteStatus.error;

  List<UnidadConOcupantes> get unidadesDisponibles => unidades
      .where((unidad) => unidad.disponible)
      .toList(growable: false);

  List<UnidadConOcupantes> get unidadesVacias => unidades
      .where((unidad) => unidad.propietario == null && unidad.ocupantes.isEmpty)
      .toList(growable: false);

  List<UnidadConOcupantes> get unidadesConOcupantes => unidades
      .where((unidad) => unidad.ocupantes.isNotEmpty)
      .toList(growable: false);

  CambioUnidadResidenteState copyWith({
    CambioUnidadResidenteStatus? status,
    SeccionCambioUnidad? seccion,
    List<OcupanteVinculado>? ocupantes,
    List<UnidadConOcupantes>? unidades,
    List<ResidenteSinUnidad>? residentesSinUnidad,
    String? busquedaResidentes,
    bool? cargandoResidentes,
    String? errorResidentes,
    bool limpiarErrorResidentes = false,
    int? anexosCompletados,
    List<CambioUnidadHistorial>? historial,
    bool? cargandoHistorial,
    bool? historialCargado,
    String? errorHistorial,
    bool limpiarErrorHistorial = false,
    bool? procesando,
    String? mensaje,
    bool limpiarMensaje = false,
  }) {
    return CambioUnidadResidenteState(
      status: status ?? this.status,
      seccion: seccion ?? this.seccion,
      ocupantes: ocupantes ?? this.ocupantes,
      unidades: unidades ?? this.unidades,
      residentesSinUnidad: residentesSinUnidad ?? this.residentesSinUnidad,
      busquedaResidentes: busquedaResidentes ?? this.busquedaResidentes,
      cargandoResidentes: cargandoResidentes ?? this.cargandoResidentes,
      errorResidentes: limpiarErrorResidentes
          ? null
          : (errorResidentes ?? this.errorResidentes),
      anexosCompletados: anexosCompletados ?? this.anexosCompletados,
      historial: historial ?? this.historial,
      cargandoHistorial: cargandoHistorial ?? this.cargandoHistorial,
      historialCargado: historialCargado ?? this.historialCargado,
      errorHistorial: limpiarErrorHistorial
          ? null
          : (errorHistorial ?? this.errorHistorial),
      procesando: procesando ?? this.procesando,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [
    status,
    seccion,
    ocupantes,
    unidades,
    residentesSinUnidad,
    busquedaResidentes,
    cargandoResidentes,
    errorResidentes,
    anexosCompletados,
    historial,
    cargandoHistorial,
    historialCargado,
    errorHistorial,
    procesando,
    mensaje,
  ];
}

class CambioUnidadResidenteBloc
    extends Bloc<CambioUnidadResidenteEvent, CambioUnidadResidenteState> {
  CambioUnidadResidenteBloc({
    required ListarOcupantesUseCase listarOcupantes,
    required ListarUnidadesCambioUnidadUseCase listarUnidades,
    required ListarHistorialCambioUnidadUseCase listarHistorial,
    required ListarResidentesSinUnidadUseCase listarResidentes,
    required MoverResidenteUseCase mover,
    required LiberarUnidadUseCase liberar,
    required AnexarResidenteUseCase anexar,
  }) : _listarOcupantes = listarOcupantes,
       _listarUnidades = listarUnidades,
       _listarHistorial = listarHistorial,
       _listarResidentes = listarResidentes,
       _mover = mover,
       _liberar = liberar,
       _anexar = anexar,
       super(const CambioUnidadResidenteState()) {
    on<CambioUnidadIniciado>(_cargar);
    on<CambioUnidadRefrescado>(_refrescar);
    on<SeccionCambioUnidadCambiada>(_cambiarSeccion);
    on<HistorialCambiosSolicitado>(_cargarHistorial);
    on<ResidentesSinUnidadSolicitados>(_cargarResidentes);
    on<ResidenteMovido>(_moverResidente);
    on<UnidadLiberada>(_liberarUnidad);
    on<AnexarResidenteSolicitado>(_anexarResidente);
    on<MensajeCambioUnidadConsumido>(
      (event, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ListarOcupantesUseCase _listarOcupantes;
  final ListarUnidadesCambioUnidadUseCase _listarUnidades;
  final ListarHistorialCambioUnidadUseCase _listarHistorial;
  final ListarResidentesSinUnidadUseCase _listarResidentes;
  final MoverResidenteUseCase _mover;
  final LiberarUnidadUseCase _liberar;
  final AnexarResidenteUseCase _anexar;

  Future<void> _cargar(
    CambioUnidadIniciado event,
    Emitter<CambioUnidadResidenteState> emit,
  ) async {
    await _cargarDatos(emit, bloquear: true);
  }

  Future<void> _refrescar(
    CambioUnidadRefrescado event,
    Emitter<CambioUnidadResidenteState> emit,
  ) async {
    await _cargarDatos(emit, bloquear: true);
  }

  void _cambiarSeccion(
    SeccionCambioUnidadCambiada event,
    Emitter<CambioUnidadResidenteState> emit,
  ) {
    if (state.seccion == event.seccion) return;
    emit(state.copyWith(seccion: event.seccion));
  }

  Future<void> _cargarHistorial(
    HistorialCambiosSolicitado event,
    Emitter<CambioUnidadResidenteState> emit,
  ) async {
    emit(
      state.copyWith(
        cargandoHistorial: true,
        limpiarErrorHistorial: true,
      ),
    );

    final resultado = await _listarHistorial();

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          cargandoHistorial: false,
          historialCargado: false,
          errorHistorial: failure.message,
        ),
      ),
      (cambios) => emit(
        state.copyWith(
          cargandoHistorial: false,
          historialCargado: true,
          historial: cambios,
          limpiarErrorHistorial: true,
        ),
      ),
    );
  }

  Future<void> _cargarResidentes(
    ResidentesSinUnidadSolicitados event,
    Emitter<CambioUnidadResidenteState> emit,
  ) async {
    final email = event.email.trim();

    if (email.length < 3) {
      emit(
        state.copyWith(
          busquedaResidentes: email,
          residentesSinUnidad: const [],
          cargandoResidentes: false,
          limpiarErrorResidentes: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        busquedaResidentes: email,
        cargandoResidentes: true,
        limpiarErrorResidentes: true,
      ),
    );

    final resultado = await _listarResidentes(email: email);

    if (state.busquedaResidentes != email) {
      return;
    }

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          cargandoResidentes: false,
          errorResidentes: failure.message,
        ),
      ),
      (residentes) => emit(
        state.copyWith(
          cargandoResidentes: false,
          residentesSinUnidad: residentes,
          limpiarErrorResidentes: true,
        ),
      ),
    );
  }

  Future<void> _moverResidente(
    ResidenteMovido event,
    Emitter<CambioUnidadResidenteState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));

    final resultado = await _mover(
      vinculoId: event.vinculoId,
      unidadPrincipalId: event.unidadPrincipalId,
    );

    final error = resultado.fold<String?>(
      (failure) => failure.message,
      (_) => null,
    );

    if (error != null) {
      emit(state.copyWith(procesando: false, mensaje: error));
      return;
    }

    await _cargarDatos(
      emit,
      bloquear: false,
      mensajeExito: 'Residente movido de unidad.',
    );
    emit(
      state.copyWith(
        historial: const [],
        historialCargado: false,
        cargandoHistorial: false,
        limpiarErrorHistorial: true,
      ),
    );
  }

  Future<void> _liberarUnidad(
    UnidadLiberada event,
    Emitter<CambioUnidadResidenteState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));

    final resultado = await _liberar(
      unidadPrincipalId: event.unidadPrincipalId,
    );

    final error = resultado.fold<String?>(
      (failure) => failure.message,
      (_) => null,
    );

    if (error != null) {
      emit(state.copyWith(procesando: false, mensaje: error));
      return;
    }

    await _cargarDatos(
      emit,
      bloquear: false,
      mensajeExito: 'Unidad liberada.',
    );
    emit(
      state.copyWith(
        historial: const [],
        historialCargado: false,
        cargandoHistorial: false,
        limpiarErrorHistorial: true,
      ),
    );
  }

  Future<void> _anexarResidente(
    AnexarResidenteSolicitado event,
    Emitter<CambioUnidadResidenteState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));

    final resultado = await _anexar(
      usuarioId: event.usuarioId,
      unidadPrincipalId: event.unidadPrincipalId,
      tipoVinculo: event.tipoVinculo,
    );

    final error = resultado.fold<String?>(
      (failure) => failure.message,
      (_) => null,
    );

    if (error != null) {
      emit(state.copyWith(procesando: false, mensaje: error));
      return;
    }

    await _cargarDatos(
      emit,
      bloquear: false,
      mensajeExito: 'Residente anexado a la unidad.',
    );

    final busqueda = state.busquedaResidentes;
    if (busqueda.trim().length >= 3) {
      await _cargarResidentes(
        ResidentesSinUnidadSolicitados(busqueda),
        emit,
      );
    }

    emit(
      state.copyWith(
        historial: const [],
        historialCargado: false,
        cargandoHistorial: false,
        limpiarErrorHistorial: true,
        anexosCompletados: state.anexosCompletados + 1,
      ),
    );
  }

  Future<void> _cargarDatos(
    Emitter<CambioUnidadResidenteState> emit, {
    required bool bloquear,
    String? mensajeExito,
  }) async {
    if (bloquear) {
      emit(
        state.copyWith(
          status: CambioUnidadResidenteStatus.cargando,
          limpiarMensaje: true,
        ),
      );
    }

    final ocupantesResultado = await _listarOcupantes();
    final unidadesResultado = await _listarUnidades();

    String? error;
    List<OcupanteVinculado>? ocupantes;
    List<UnidadConOcupantes>? unidades;

    ocupantesResultado.fold(
      (failure) => error = failure.message,
      (resultado) => ocupantes = resultado,
    );
    unidadesResultado.fold(
      (failure) => error ??= failure.message,
      (resultado) => unidades = resultado,
    );

    emit(
      state.copyWith(
        status: error == null
            ? CambioUnidadResidenteStatus.cargado
            : CambioUnidadResidenteStatus.error,
        ocupantes: ocupantes ?? state.ocupantes,
        unidades: unidades ?? state.unidades,
        procesando: false,
        mensaje: error ?? mensajeExito,
        limpiarMensaje: error == null && mensajeExito == null,
      ),
    );
  }
}
