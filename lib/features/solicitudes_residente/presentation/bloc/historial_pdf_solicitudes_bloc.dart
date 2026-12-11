// ignore_for_file: prefer_initializing_formals
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/historial_pdf_solicitudes.dart';
import '../../domain/usecases/descargar_historial_pdf_solicitudes_usecase.dart';
import '../../domain/usecases/listar_historial_pdf_solicitudes_usecase.dart';
import '../../domain/usecases/recuperar_historial_pdf_solicitudes_usecase.dart';
import '../../domain/usecases/vista_previa_historial_pdf_solicitudes_usecase.dart';

sealed class HistorialPdfSolicitudesEvent {
  const HistorialPdfSolicitudesEvent();
}

final class HistorialSolicitado extends HistorialPdfSolicitudesEvent {
  const HistorialSolicitado();
}

final class TipoHistorialCambiado extends HistorialPdfSolicitudesEvent {
  const TipoHistorialCambiado(this.tipo);

  final TipoHistorialPdfSolicitudes tipo;
}

final class HistorialDescargado extends HistorialPdfSolicitudesEvent {
  const HistorialDescargado(this.reporte);

  final HistorialPdfSolicitudesGuardado reporte;
}

/// Pide al servidor generar y guardar el PDF de un día o mes ya terminado.
final class HistorialRecuperado extends HistorialPdfSolicitudesEvent {
  const HistorialRecuperado(this.tipo, this.clave);

  final TipoHistorialPdfSolicitudes tipo;
  final String clave;
}

final class VistaPreviaHistorialSolicitada
    extends HistorialPdfSolicitudesEvent {
  const VistaPreviaHistorialSolicitada();
}

final class PdfHistorialConsumido extends HistorialPdfSolicitudesEvent {
  const PdfHistorialConsumido();
}

final class MensajeHistorialConsumido extends HistorialPdfSolicitudesEvent {
  const MensajeHistorialConsumido();
}

final class HistorialPdfSolicitudesLimpiado
    extends HistorialPdfSolicitudesEvent {
  const HistorialPdfSolicitudesLimpiado();
}

enum HistorialPdfSolicitudesStatus { inicial, cargando, cargado, error }

class HistorialPdfSolicitudesState extends Equatable {
  const HistorialPdfSolicitudesState({
    this.status = HistorialPdfSolicitudesStatus.inicial,
    this.tipo = TipoHistorialPdfSolicitudes.diario,
    this.reportes = const [],
    this.procesando = false,
    this.mensaje,
    this.pdf,
    this.nombrePdf,
  });

  final HistorialPdfSolicitudesStatus status;
  final TipoHistorialPdfSolicitudes tipo;
  final List<HistorialPdfSolicitudesGuardado> reportes;

  /// Hay una descarga, recuperación o vista previa en curso.
  final bool procesando;
  final String? mensaje;
  final Uint8List? pdf;
  final String? nombrePdf;

  bool get cargando => status == HistorialPdfSolicitudesStatus.cargando;

  HistorialPdfSolicitudesState copyWith({
    HistorialPdfSolicitudesStatus? status,
    TipoHistorialPdfSolicitudes? tipo,
    List<HistorialPdfSolicitudesGuardado>? reportes,
    bool? procesando,
    String? mensaje,
    bool limpiarMensaje = false,
    Uint8List? pdf,
    String? nombrePdf,
    bool limpiarPdf = false,
  }) {
    return HistorialPdfSolicitudesState(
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

class HistorialPdfSolicitudesBloc
    extends Bloc<HistorialPdfSolicitudesEvent, HistorialPdfSolicitudesState> {
  HistorialPdfSolicitudesBloc({
    required ListarHistorialPdfSolicitudesUseCase listar,
    required RecuperarHistorialPdfSolicitudesUseCase recuperar,
    required DescargarHistorialPdfSolicitudesUseCase descargar,
    required VistaPreviaHistorialPdfSolicitudesUseCase vistaPrevia,
  }) : _listar = listar,
       _recuperar = recuperar,
       _descargar = descargar,
       _vistaPrevia = vistaPrevia,
       super(const HistorialPdfSolicitudesState()) {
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
    on<HistorialPdfSolicitudesLimpiado>(
      (_, emit) => emit(const HistorialPdfSolicitudesState()),
    );
  }

  final ListarHistorialPdfSolicitudesUseCase _listar;
  final RecuperarHistorialPdfSolicitudesUseCase _recuperar;
  final DescargarHistorialPdfSolicitudesUseCase _descargar;
  final VistaPreviaHistorialPdfSolicitudesUseCase _vistaPrevia;

  Future<void> _onTipoCambiado(
    TipoHistorialCambiado event,
    Emitter<HistorialPdfSolicitudesState> emit,
  ) async {
    emit(state.copyWith(tipo: event.tipo, reportes: const []));
    await _cargar(emit);
  }

  Future<void> _cargar(Emitter<HistorialPdfSolicitudesState> emit) async {
    emit(
      state.copyWith(
        status: HistorialPdfSolicitudesStatus.cargando,
        limpiarMensaje: true,
      ),
    );

    final resultado = await _listar.execute(tipo: state.tipo);

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: HistorialPdfSolicitudesStatus.error,
          mensaje: failure.message,
        ),
      ),
      (reportes) => emit(
        state.copyWith(
          status: HistorialPdfSolicitudesStatus.cargado,
          reportes: reportes,
        ),
      ),
    );
  }

  Future<void> _onDescargado(
    HistorialDescargado event,
    Emitter<HistorialPdfSolicitudesState> emit,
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
              'historial_pdf_solicitudes_${event.reporte.tipo.name}_${event.reporte.clave}.pdf',
        ),
      ),
    );
  }

  Future<void> _onRecuperado(
    HistorialRecuperado event,
    Emitter<HistorialPdfSolicitudesState> emit,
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
              'historial_pdf_solicitudes_${reporte.tipo.name}_${reporte.clave}.pdf',
        ),
      ),
    );
  }

  Future<void> _onVistaPrevia(
    VistaPreviaHistorialSolicitada event,
    Emitter<HistorialPdfSolicitudesState> emit,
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
          nombrePdf: 'historial_pdf_solicitudes_parcial_$fecha.pdf',
        ),
      ),
    );
  }
}
