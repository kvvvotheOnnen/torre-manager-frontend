// ignore_for_file: prefer_initializing_formals
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/historial_quincho.dart';
import '../../domain/usecases/descargar_historial_quincho_usecase.dart';
import '../../domain/usecases/listar_historial_quincho_usecase.dart';
import '../../domain/usecases/recuperar_historial_quincho_usecase.dart';
import '../../domain/usecases/vista_previa_historial_quincho_usecase.dart';

sealed class HistorialQuinchoEvent {
  const HistorialQuinchoEvent();
}

final class HistorialSolicitado extends HistorialQuinchoEvent {
  const HistorialSolicitado();
}

final class TipoHistorialCambiado extends HistorialQuinchoEvent {
  const TipoHistorialCambiado(this.tipo);

  final TipoHistorialQuincho tipo;
}

final class HistorialDescargado extends HistorialQuinchoEvent {
  const HistorialDescargado(this.reporte);

  final HistorialQuinchoGuardado reporte;
}

/// Pide al servidor generar y guardar el PDF de un día o mes ya terminado.
final class HistorialRecuperado extends HistorialQuinchoEvent {
  const HistorialRecuperado(this.tipo, this.clave);

  final TipoHistorialQuincho tipo;
  final String clave;
}

final class VistaPreviaHistorialSolicitada extends HistorialQuinchoEvent {
  const VistaPreviaHistorialSolicitada();
}

final class PdfHistorialConsumido extends HistorialQuinchoEvent {
  const PdfHistorialConsumido();
}

final class MensajeHistorialConsumido extends HistorialQuinchoEvent {
  const MensajeHistorialConsumido();
}

final class HistorialQuinchoLimpiado extends HistorialQuinchoEvent {
  const HistorialQuinchoLimpiado();
}

enum HistorialQuinchoStatus { inicial, cargando, cargado, error }

class HistorialQuinchoState extends Equatable {
  const HistorialQuinchoState({
    this.status = HistorialQuinchoStatus.inicial,
    this.tipo = TipoHistorialQuincho.diario,
    this.reportes = const [],
    this.procesando = false,
    this.mensaje,
    this.pdf,
    this.nombrePdf,
  });

  final HistorialQuinchoStatus status;
  final TipoHistorialQuincho tipo;
  final List<HistorialQuinchoGuardado> reportes;

  /// Hay una descarga, recuperación o vista previa en curso.
  final bool procesando;
  final String? mensaje;
  final Uint8List? pdf;
  final String? nombrePdf;

  bool get cargando => status == HistorialQuinchoStatus.cargando;

  HistorialQuinchoState copyWith({
    HistorialQuinchoStatus? status,
    TipoHistorialQuincho? tipo,
    List<HistorialQuinchoGuardado>? reportes,
    bool? procesando,
    String? mensaje,
    bool limpiarMensaje = false,
    Uint8List? pdf,
    String? nombrePdf,
    bool limpiarPdf = false,
  }) {
    return HistorialQuinchoState(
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

class HistorialQuinchoBloc
    extends Bloc<HistorialQuinchoEvent, HistorialQuinchoState> {
  HistorialQuinchoBloc({
    required ListarHistorialQuinchoUseCase listar,
    required RecuperarHistorialQuinchoUseCase recuperar,
    required DescargarHistorialQuinchoUseCase descargar,
    required VistaPreviaHistorialQuinchoUseCase vistaPrevia,
  }) : _listar = listar,
       _recuperar = recuperar,
       _descargar = descargar,
       _vistaPrevia = vistaPrevia,
       super(const HistorialQuinchoState()) {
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
    on<HistorialQuinchoLimpiado>(
      (_, emit) => emit(const HistorialQuinchoState()),
    );
  }

  final ListarHistorialQuinchoUseCase _listar;
  final RecuperarHistorialQuinchoUseCase _recuperar;
  final DescargarHistorialQuinchoUseCase _descargar;
  final VistaPreviaHistorialQuinchoUseCase _vistaPrevia;

  Future<void> _onTipoCambiado(
    TipoHistorialCambiado event,
    Emitter<HistorialQuinchoState> emit,
  ) async {
    emit(state.copyWith(tipo: event.tipo, reportes: const []));
    await _cargar(emit);
  }

  Future<void> _cargar(Emitter<HistorialQuinchoState> emit) async {
    emit(
      state.copyWith(
        status: HistorialQuinchoStatus.cargando,
        limpiarMensaje: true,
      ),
    );

    final resultado = await _listar.execute(tipo: state.tipo);

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: HistorialQuinchoStatus.error,
          mensaje: failure.message,
        ),
      ),
      (reportes) => emit(
        state.copyWith(
          status: HistorialQuinchoStatus.cargado,
          reportes: reportes,
        ),
      ),
    );
  }

  Future<void> _onDescargado(
    HistorialDescargado event,
    Emitter<HistorialQuinchoState> emit,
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
              'historial_quincho_${event.reporte.tipo.name}_${event.reporte.clave}.pdf',
        ),
      ),
    );
  }

  Future<void> _onRecuperado(
    HistorialRecuperado event,
    Emitter<HistorialQuinchoState> emit,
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
              'historial_quincho_${reporte.tipo.name}_${reporte.clave}.pdf',
        ),
      ),
    );
  }

  Future<void> _onVistaPrevia(
    VistaPreviaHistorialSolicitada event,
    Emitter<HistorialQuinchoState> emit,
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
          nombrePdf: 'historial_quincho_parcial_$fecha.pdf',
        ),
      ),
    );
  }
}
