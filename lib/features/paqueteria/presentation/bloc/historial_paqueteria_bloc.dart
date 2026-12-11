// ignore_for_file: prefer_initializing_formals
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/historial_paqueteria.dart';
import '../../domain/usecases/descargar_historial_paqueteria_usecase.dart';
import '../../domain/usecases/listar_historial_paqueteria_usecase.dart';
import '../../domain/usecases/recuperar_historial_paqueteria_usecase.dart';
import '../../domain/usecases/vista_previa_historial_paqueteria_usecase.dart';

sealed class HistorialPaqueteriaEvent {
  const HistorialPaqueteriaEvent();
}

final class HistorialSolicitado extends HistorialPaqueteriaEvent {
  const HistorialSolicitado();
}

final class TipoHistorialCambiado extends HistorialPaqueteriaEvent {
  const TipoHistorialCambiado(this.tipo);

  final TipoHistorialPaqueteria tipo;
}

final class HistorialDescargado extends HistorialPaqueteriaEvent {
  const HistorialDescargado(this.reporte);

  final HistorialPaqueteriaGuardado reporte;
}

/// Pide al servidor generar y guardar el PDF de un día o mes ya terminado.
final class HistorialRecuperado extends HistorialPaqueteriaEvent {
  const HistorialRecuperado(this.tipo, this.clave);

  final TipoHistorialPaqueteria tipo;
  final String clave;
}

final class VistaPreviaHistorialSolicitada extends HistorialPaqueteriaEvent {
  const VistaPreviaHistorialSolicitada();
}

final class PdfHistorialConsumido extends HistorialPaqueteriaEvent {
  const PdfHistorialConsumido();
}

final class MensajeHistorialConsumido extends HistorialPaqueteriaEvent {
  const MensajeHistorialConsumido();
}

final class HistorialPaqueteriaLimpiado extends HistorialPaqueteriaEvent {
  const HistorialPaqueteriaLimpiado();
}

enum HistorialPaqueteriaStatus { inicial, cargando, cargado, error }

class HistorialPaqueteriaState extends Equatable {
  const HistorialPaqueteriaState({
    this.status = HistorialPaqueteriaStatus.inicial,
    this.tipo = TipoHistorialPaqueteria.diario,
    this.reportes = const [],
    this.procesando = false,
    this.mensaje,
    this.pdf,
    this.nombrePdf,
  });

  final HistorialPaqueteriaStatus status;
  final TipoHistorialPaqueteria tipo;
  final List<HistorialPaqueteriaGuardado> reportes;

  /// Hay una descarga, recuperación o vista previa en curso.
  final bool procesando;
  final String? mensaje;
  final Uint8List? pdf;
  final String? nombrePdf;

  bool get cargando => status == HistorialPaqueteriaStatus.cargando;

  HistorialPaqueteriaState copyWith({
    HistorialPaqueteriaStatus? status,
    TipoHistorialPaqueteria? tipo,
    List<HistorialPaqueteriaGuardado>? reportes,
    bool? procesando,
    String? mensaje,
    bool limpiarMensaje = false,
    Uint8List? pdf,
    String? nombrePdf,
    bool limpiarPdf = false,
  }) {
    return HistorialPaqueteriaState(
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

class HistorialPaqueteriaBloc
    extends Bloc<HistorialPaqueteriaEvent, HistorialPaqueteriaState> {
  HistorialPaqueteriaBloc({
    required ListarHistorialPaqueteriaUseCase listar,
    required RecuperarHistorialPaqueteriaUseCase recuperar,
    required DescargarHistorialPaqueteriaUseCase descargar,
    required VistaPreviaHistorialPaqueteriaUseCase vistaPrevia,
  }) : _listar = listar,
       _recuperar = recuperar,
       _descargar = descargar,
       _vistaPrevia = vistaPrevia,
       super(const HistorialPaqueteriaState()) {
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
    on<HistorialPaqueteriaLimpiado>(
      (_, emit) => emit(const HistorialPaqueteriaState()),
    );
  }

  final ListarHistorialPaqueteriaUseCase _listar;
  final RecuperarHistorialPaqueteriaUseCase _recuperar;
  final DescargarHistorialPaqueteriaUseCase _descargar;
  final VistaPreviaHistorialPaqueteriaUseCase _vistaPrevia;

  Future<void> _onTipoCambiado(
    TipoHistorialCambiado event,
    Emitter<HistorialPaqueteriaState> emit,
  ) async {
    emit(state.copyWith(tipo: event.tipo, reportes: const []));
    await _cargar(emit);
  }

  Future<void> _cargar(Emitter<HistorialPaqueteriaState> emit) async {
    emit(
      state.copyWith(
        status: HistorialPaqueteriaStatus.cargando,
        limpiarMensaje: true,
      ),
    );

    final resultado = await _listar.execute(tipo: state.tipo);

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: HistorialPaqueteriaStatus.error,
          mensaje: failure.message,
        ),
      ),
      (reportes) => emit(
        state.copyWith(
          status: HistorialPaqueteriaStatus.cargado,
          reportes: reportes,
        ),
      ),
    );
  }

  Future<void> _onDescargado(
    HistorialDescargado event,
    Emitter<HistorialPaqueteriaState> emit,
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
              'historial_paqueteria_${event.reporte.tipo.name}_${event.reporte.clave}.pdf',
        ),
      ),
    );
  }

  Future<void> _onRecuperado(
    HistorialRecuperado event,
    Emitter<HistorialPaqueteriaState> emit,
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
              'historial_paqueteria_${reporte.tipo.name}_${reporte.clave}.pdf',
        ),
      ),
    );
  }

  Future<void> _onVistaPrevia(
    VistaPreviaHistorialSolicitada event,
    Emitter<HistorialPaqueteriaState> emit,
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
          nombrePdf: 'historial_paqueteria_parcial_$fecha.pdf',
        ),
      ),
    );
  }
}
