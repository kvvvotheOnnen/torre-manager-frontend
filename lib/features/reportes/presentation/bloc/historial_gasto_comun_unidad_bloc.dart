import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/unidad_reporte.dart';
import '../../domain/usecases/generar_historial_gasto_comun_unidad_usecase.dart';
import '../../domain/usecases/listar_unidades_reporte_usecase.dart';

sealed class HistorialGastoComunUnidadEvent {
  const HistorialGastoComunUnidadEvent();
}

final class UnidadesHistorialSolicitadas
    extends HistorialGastoComunUnidadEvent {
  const UnidadesHistorialSolicitadas();
}

final class HistorialUnidadSolicitado extends HistorialGastoComunUnidadEvent {
  const HistorialUnidadSolicitado({
    required this.unidad,
    required this.desde,
    required this.hasta,
  });

  final UnidadReporte unidad;
  final DateTime desde;
  final DateTime hasta;
}

final class HistorialPdfConsumido extends HistorialGastoComunUnidadEvent {
  const HistorialPdfConsumido();
}

final class MensajeHistorialConsumido extends HistorialGastoComunUnidadEvent {
  const MensajeHistorialConsumido();
}

class HistorialGastoComunUnidadState extends Equatable {
  const HistorialGastoComunUnidadState({
    this.unidades = const [],
    this.cargandoUnidades = false,
    this.unidadesCargadas = false,
    this.generando = false,
    this.pdf,
    this.nombrePdf,
    this.mensaje,
  });

  final List<UnidadReporte> unidades;
  final bool cargandoUnidades;
  final bool unidadesCargadas;
  final bool generando;
  final Uint8List? pdf;
  final String? nombrePdf;
  final String? mensaje;

  HistorialGastoComunUnidadState copyWith({
    List<UnidadReporte>? unidades,
    bool? cargandoUnidades,
    bool? unidadesCargadas,
    bool? generando,
    Uint8List? pdf,
    String? nombrePdf,
    String? mensaje,
    bool limpiarPdf = false,
    bool limpiarMensaje = false,
  }) {
    return HistorialGastoComunUnidadState(
      unidades: unidades ?? this.unidades,
      cargandoUnidades: cargandoUnidades ?? this.cargandoUnidades,
      unidadesCargadas: unidadesCargadas ?? this.unidadesCargadas,
      generando: generando ?? this.generando,
      pdf: limpiarPdf ? null : (pdf ?? this.pdf),
      nombrePdf: limpiarPdf ? null : (nombrePdf ?? this.nombrePdf),
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [
    unidades,
    cargandoUnidades,
    unidadesCargadas,
    generando,
    pdf,
    nombrePdf,
    mensaje,
  ];
}

/// Vista previa del historial de gasto común de una unidad (no se guarda).
class HistorialGastoComunUnidadBloc
    extends
        Bloc<HistorialGastoComunUnidadEvent, HistorialGastoComunUnidadState> {
  HistorialGastoComunUnidadBloc({
    required ListarUnidadesReporteUseCase listarUnidades,
    required GenerarHistorialGastoComunUnidadUseCase generar,
    DateTime Function()? ahora,
  }) : _listar = listarUnidades,
       _generarHistorial = generar,
       _ahora = ahora ?? DateTime.now,
       super(const HistorialGastoComunUnidadState()) {
    on<UnidadesHistorialSolicitadas>(_onUnidades);
    on<HistorialUnidadSolicitado>(_onGenerar);
    on<HistorialPdfConsumido>(
      (event, emit) => emit(state.copyWith(limpiarPdf: true)),
    );
    on<MensajeHistorialConsumido>(
      (event, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ListarUnidadesReporteUseCase _listar;
  final GenerarHistorialGastoComunUnidadUseCase _generarHistorial;
  final DateTime Function() _ahora;

  Future<void> _onUnidades(
    UnidadesHistorialSolicitadas event,
    Emitter<HistorialGastoComunUnidadState> emit,
  ) async {
    if (state.cargandoUnidades) return;

    emit(
      state.copyWith(
        cargandoUnidades: true,
        unidadesCargadas: false,
        unidades: const [],
        limpiarMensaje: true,
      ),
    );

    final resultado = await _listar.execute();

    resultado.fold(
      (failure) => emit(
        state.copyWith(cargandoUnidades: false, mensaje: failure.message),
      ),
      (unidades) => emit(
        state.copyWith(
          cargandoUnidades: false,
          unidadesCargadas: true,
          unidades: unidades,
        ),
      ),
    );
  }

  Future<void> _onGenerar(
    HistorialUnidadSolicitado event,
    Emitter<HistorialGastoComunUnidadState> emit,
  ) async {
    if (state.generando) return;

    emit(state.copyWith(generando: true, limpiarMensaje: true));

    final resultado = await _generarHistorial.execute(
      unidadId: event.unidad.id,
      desde: event.desde,
      hasta: event.hasta,
      hoy: _ahora(),
    );

    final desde = GenerarHistorialGastoComunUnidadUseCase.periodoDe(
      event.desde,
    );
    final hasta = GenerarHistorialGastoComunUnidadUseCase.periodoDe(
      event.hasta,
    );

    resultado.fold(
      (failure) =>
          emit(state.copyWith(generando: false, mensaje: failure.message)),
      (bytes) => emit(
        state.copyWith(
          generando: false,
          pdf: Uint8List.fromList(bytes),
          nombrePdf:
              'historial-gasto-comun-${_slug(event.unidad.etiqueta)}'
              '-$desde-a-$hasta.pdf',
        ),
      ),
    );
  }

  static String _slug(String texto) {
    final limpio = texto
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return limpio.isEmpty ? 'unidad' : limpio;
  }
}
