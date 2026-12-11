// ignore_for_file: prefer_initializing_formals
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/historial_cambio_unidad.dart';
import '../../domain/usecases/descargar_historial_cambio_unidad_usecase.dart';
import '../../domain/usecases/listar_historial_pdf_cambio_unidad_usecase.dart';
import '../../domain/usecases/recuperar_historial_cambio_unidad_usecase.dart';
import '../../domain/usecases/vista_previa_historial_cambio_unidad_usecase.dart';

sealed class HistorialCambioUnidadEvent {
  const HistorialCambioUnidadEvent();
}

final class HistorialSolicitado extends HistorialCambioUnidadEvent {
  const HistorialSolicitado();
}

final class TipoHistorialCambiado extends HistorialCambioUnidadEvent {
  const TipoHistorialCambiado(this.tipo);

  final TipoHistorialCambioUnidad tipo;
}

final class HistorialDescargado extends HistorialCambioUnidadEvent {
  const HistorialDescargado(this.reporte);

  final HistorialCambioUnidadGuardado reporte;
}

/// Pide al servidor generar y guardar el PDF de un día o mes ya terminado.
final class HistorialRecuperado extends HistorialCambioUnidadEvent {
  const HistorialRecuperado(this.tipo, this.clave);

  final TipoHistorialCambioUnidad tipo;
  final String clave;
}

final class VistaPreviaHistorialSolicitada extends HistorialCambioUnidadEvent {
  const VistaPreviaHistorialSolicitada();
}

final class PdfHistorialConsumido extends HistorialCambioUnidadEvent {
  const PdfHistorialConsumido();
}

final class MensajeHistorialConsumido extends HistorialCambioUnidadEvent {
  const MensajeHistorialConsumido();
}

final class HistorialCambioUnidadLimpiado extends HistorialCambioUnidadEvent {
  const HistorialCambioUnidadLimpiado();
}

enum HistorialCambioUnidadStatus { inicial, cargando, cargado, error }

class HistorialCambioUnidadState extends Equatable {
  const HistorialCambioUnidadState({
    this.status = HistorialCambioUnidadStatus.inicial,
    this.tipo = TipoHistorialCambioUnidad.diario,
    this.reportes = const [],
    this.procesando = false,
    this.mensaje,
    this.pdf,
    this.nombrePdf,
  });

  final HistorialCambioUnidadStatus status;
  final TipoHistorialCambioUnidad tipo;
  final List<HistorialCambioUnidadGuardado> reportes;

  /// Hay una descarga, recuperación o vista previa en curso.
  final bool procesando;
  final String? mensaje;
  final Uint8List? pdf;
  final String? nombrePdf;

  bool get cargando => status == HistorialCambioUnidadStatus.cargando;

  HistorialCambioUnidadState copyWith({
    HistorialCambioUnidadStatus? status,
    TipoHistorialCambioUnidad? tipo,
    List<HistorialCambioUnidadGuardado>? reportes,
    bool? procesando,
    String? mensaje,
    bool limpiarMensaje = false,
    Uint8List? pdf,
    String? nombrePdf,
    bool limpiarPdf = false,
  }) {
    return HistorialCambioUnidadState(
      status: status ?? this.status,
      tipo: tipo ?? this.tipo,
      reportes: reportes ?? this.reportes,
      procesando: procesando ?? this.procesando,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
      pdf: limpiarPdf ? null : (pdf ?? this.pdf),
      nombrePdf: limpiarPdf ? null : (nombrePdf ?? this.nombrePdf),
    );
  }

  @override
  List<Object?> get props => [
    status,
    tipo,
    reportes,
    procesando,
    mensaje,
    pdf,
    nombrePdf,
  ];
}

class HistorialCambioUnidadBloc
    extends Bloc<HistorialCambioUnidadEvent, HistorialCambioUnidadState> {
  HistorialCambioUnidadBloc({
    required ListarHistorialPdfCambioUnidadUseCase listar,
    required RecuperarHistorialCambioUnidadUseCase recuperar,
    required DescargarHistorialCambioUnidadUseCase descargar,
    required VistaPreviaHistorialCambioUnidadUseCase vistaPrevia,
  }) : _listar = listar,
       _recuperar = recuperar,
       _descargar = descargar,
       _vistaPrevia = vistaPrevia,
       super(const HistorialCambioUnidadState()) {
    on<HistorialSolicitado>((_, emit) => _cargar(emit));
    on<TipoHistorialCambiado>(_onTipoCambiado);
    on<HistorialDescargado>(_onDescargado);
    on<HistorialRecuperado>(_onRecuperado);
    on<VistaPreviaHistorialSolicitada>(_onVistaPrevia);
    on<PdfHistorialConsumido>(
      (_, emit) => emit(state.copyWith(limpiarPdf: true)),
    );
    on<MensajeHistorialConsumido>(
      (_, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
    on<HistorialCambioUnidadLimpiado>(
      (_, emit) => emit(const HistorialCambioUnidadState()),
    );
  }

  final ListarHistorialPdfCambioUnidadUseCase _listar;
  final RecuperarHistorialCambioUnidadUseCase _recuperar;
  final DescargarHistorialCambioUnidadUseCase _descargar;
  final VistaPreviaHistorialCambioUnidadUseCase _vistaPrevia;

  Future<void> _onTipoCambiado(
    TipoHistorialCambiado event,
    Emitter<HistorialCambioUnidadState> emit,
  ) async {
    emit(state.copyWith(tipo: event.tipo, reportes: const []));
    await _cargar(emit);
  }

  Future<void> _cargar(Emitter<HistorialCambioUnidadState> emit) async {
    emit(
      state.copyWith(
        status: HistorialCambioUnidadStatus.cargando,
        limpiarMensaje: true,
      ),
    );

    final resultado = await _listar.execute(tipo: state.tipo);

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: HistorialCambioUnidadStatus.error,
          mensaje: failure.message,
        ),
      ),
      (reportes) => emit(
        state.copyWith(
          status: HistorialCambioUnidadStatus.cargado,
          reportes: reportes,
        ),
      ),
    );
  }

  Future<void> _onDescargado(
    HistorialDescargado event,
    Emitter<HistorialCambioUnidadState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));

    final resultado = await _descargar.execute(event.reporte);

    resultado.fold(
      (failure) =>
          emit(state.copyWith(procesando: false, mensaje: failure.message)),
      (bytes) => emit(
        state.copyWith(
          procesando: false,
          pdf: Uint8List.fromList(bytes),
          nombrePdf:
              'historial_cambio_unidad_${event.reporte.tipo.name}_${event.reporte.clave}.pdf',
        ),
      ),
    );
  }

  Future<void> _onRecuperado(
    HistorialRecuperado event,
    Emitter<HistorialCambioUnidadState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));

    final recuperado = await _recuperar.execute(event.tipo, event.clave);

    final reporte = recuperado.fold((failure) {
      emit(state.copyWith(procesando: false, mensaje: failure.message));
      return null;
    }, (reporte) => reporte);

    if (reporte == null) return;

    if (state.tipo == event.tipo) {
      final reportes = [
        reporte,
        ...state.reportes.where((r) => r.clave != reporte.clave),
      ]..sort((a, b) => b.clave.compareTo(a.clave));
      emit(state.copyWith(reportes: reportes));
    }

    final descarga = await _descargar.execute(reporte);

    descarga.fold(
      (failure) =>
          emit(state.copyWith(procesando: false, mensaje: failure.message)),
      (bytes) => emit(
        state.copyWith(
          procesando: false,
          pdf: Uint8List.fromList(bytes),
          nombrePdf:
              'historial_cambio_unidad_${reporte.tipo.name}_${reporte.clave}.pdf',
        ),
      ),
    );
  }

  Future<void> _onVistaPrevia(
    VistaPreviaHistorialSolicitada event,
    Emitter<HistorialCambioUnidadState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));

    final resultado = await _vistaPrevia.execute();
    final hoy = DateTime.now();
    final fecha =
        '${hoy.year}-${hoy.month.toString().padLeft(2, '0')}-${hoy.day.toString().padLeft(2, '0')}';

    resultado.fold(
      (failure) =>
          emit(state.copyWith(procesando: false, mensaje: failure.message)),
      (bytes) => emit(
        state.copyWith(
          procesando: false,
          pdf: Uint8List.fromList(bytes),
          nombrePdf: 'historial_cambio_unidad_parcial_$fecha.pdf',
        ),
      ),
    );
  }
}
