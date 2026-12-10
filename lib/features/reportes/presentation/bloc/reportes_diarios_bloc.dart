// ignore_for_file: prefer_initializing_formals
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/reporte_diario.dart';
import '../../domain/usecases/descargar_reporte_diario_usecase.dart';
import '../../domain/usecases/exportar_pagos_gasto_comun_usecase.dart';
import '../../domain/usecases/generar_reporte_diario_usecase.dart';
import '../../domain/usecases/listar_reportes_diarios_usecase.dart';
import '../../domain/usecases/previsualizar_reporte_diario_usecase.dart';

sealed class ReportesDiariosEvent {
  const ReportesDiariosEvent();
}

final class ReportesSolicitados extends ReportesDiariosEvent {
  const ReportesSolicitados({this.fecha});

  final DateTime? fecha;
}

final class ReporteGenerado extends ReportesDiariosEvent {
  const ReporteGenerado({this.forzar = false});

  final bool forzar;
}

final class ReporteDescargado extends ReportesDiariosEvent {
  const ReporteDescargado();
}

final class VistaPreviaSolicitada extends ReportesDiariosEvent {
  const VistaPreviaSolicitada();
}

/// Exporta el PDF de pagos de gasto común del mes indicado.
final class PagosGastoComunExportados extends ReportesDiariosEvent {
  const PagosGastoComunExportados(this.mes);

  final DateTime mes;
}

final class DescargaConsumida extends ReportesDiariosEvent {
  const DescargaConsumida();
}

final class MensajeReportesConsumido extends ReportesDiariosEvent {
  const MensajeReportesConsumido();
}

enum ReportesDiariosStatus { inicial, cargando, cargado, error }

class ReportesDiariosState extends Equatable {
  const ReportesDiariosState({
    this.status = ReportesDiariosStatus.inicial,
    this.fecha,
    this.reportes = const [],
    this.generando = false,
    this.descargando = false,
    this.exportandoPagos = false,
    this.pdfDescargado,
    this.nombrePdf,
    this.mensaje,
  });

  final ReportesDiariosStatus status;
  final DateTime? fecha;
  final List<ReporteDiario> reportes;
  final bool generando;
  final bool descargando;
  final bool exportandoPagos;
  final Uint8List? pdfDescargado;
  final String? nombrePdf;
  final String? mensaje;

  bool get cargando => status == ReportesDiariosStatus.cargando;
  bool get tieneError => status == ReportesDiariosStatus.error;

  ReportesDiariosState copyWith({
    ReportesDiariosStatus? status,
    DateTime? fecha,
    List<ReporteDiario>? reportes,
    bool? generando,
    bool? descargando,
    bool? exportandoPagos,
    Uint8List? pdfDescargado,
    String? nombrePdf,
    String? mensaje,
    bool limpiarPdf = false,
    bool limpiarMensaje = false,
  }) {
    return ReportesDiariosState(
      status: status ?? this.status,
      fecha: fecha ?? this.fecha,
      reportes: reportes ?? this.reportes,
      generando: generando ?? this.generando,
      descargando: descargando ?? this.descargando,
      exportandoPagos: exportandoPagos ?? this.exportandoPagos,
      pdfDescargado: limpiarPdf ? null : (pdfDescargado ?? this.pdfDescargado),
      nombrePdf: limpiarPdf ? null : (nombrePdf ?? this.nombrePdf),
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
    );
  }

  @override
  List<Object?> get props => [
    status,
    fecha,
    reportes,
    generando,
    descargando,
    exportandoPagos,
    pdfDescargado,
    nombrePdf,
    mensaje,
  ];
}

class ReportesDiariosBloc
    extends Bloc<ReportesDiariosEvent, ReportesDiariosState> {
  ReportesDiariosBloc({
    required ListarReportesDiariosUseCase listar,
    required GenerarReporteDiarioUseCase generar,
    required DescargarReporteDiarioUseCase descargar,
    required PrevisualizarReporteDiarioUseCase previsualizar,
    required ExportarPagosGastoComunUseCase exportarPagos,
  }) : _listar = listar,
       _generar = generar,
       _descargar = descargar,
       _previsualizar = previsualizar,
       _exportarPagos = exportarPagos,
       super(ReportesDiariosState(fecha: _fechaPorDefecto())) {
    on<ReportesSolicitados>(_onSolicitados);
    on<ReporteGenerado>(_onGenerar);
    on<ReporteDescargado>(_onDescargar);
    on<VistaPreviaSolicitada>(_onVistaPrevia);
    on<PagosGastoComunExportados>(_onExportarPagos);
    on<DescargaConsumida>((_, emit) => emit(state.copyWith(limpiarPdf: true)));
    on<MensajeReportesConsumido>(
      (_, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ListarReportesDiariosUseCase _listar;
  final GenerarReporteDiarioUseCase _generar;
  final DescargarReporteDiarioUseCase _descargar;
  final PrevisualizarReporteDiarioUseCase _previsualizar;
  final ExportarPagosGastoComunUseCase _exportarPagos;

  Future<void> _onSolicitados(
    ReportesSolicitados event,
    Emitter<ReportesDiariosState> emit,
  ) async {
    final fecha = event.fecha ?? state.fecha ?? _fechaPorDefecto();
    emit(state.copyWith(status: ReportesDiariosStatus.cargando, fecha: fecha));

    final resultado = await _listar.execute(fecha: _formatearFecha(fecha));

    resultado.fold(
      (failure) => emit(
        state.copyWith(
          status: ReportesDiariosStatus.error,
          mensaje: failure.message,
        ),
      ),
      (reportes) => emit(
        state.copyWith(
          status: ReportesDiariosStatus.cargado,
          fecha: fecha,
          reportes: reportes,
        ),
      ),
    );
  }

  Future<void> _onGenerar(
    ReporteGenerado event,
    Emitter<ReportesDiariosState> emit,
  ) async {
    final fecha = state.fecha ?? _fechaPorDefecto();
    final hoy = DateTime.now();
    final inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);
    final fechaDia = DateTime(fecha.year, fecha.month, fecha.day);
    final esPasado = fechaDia.isBefore(inicioHoy);
    emit(state.copyWith(generando: true, limpiarMensaje: true));

    final resultado = await _generar.execute(
      _formatearFecha(fecha),
      forzar: event.forzar,
    );

    resultado.fold(
      (failure) =>
          emit(state.copyWith(generando: false, mensaje: failure.message)),
      (_) {
        emit(
          state.copyWith(
            generando: false,
            mensaje: event.forzar
                ? 'Reporte regenerado correctamente.'
                : esPasado
                ? 'Reporte recuperado correctamente.'
                : 'Reporte generado correctamente.',
          ),
        );
        add(ReportesSolicitados(fecha: fecha));
      },
    );
  }

  Future<void> _onDescargar(
    ReporteDescargado event,
    Emitter<ReportesDiariosState> emit,
  ) async {
    final fecha = state.fecha ?? _fechaPorDefecto();
    emit(state.copyWith(descargando: true, limpiarMensaje: true));

    final resultado = await _descargar.execute(_formatearFecha(fecha));

    resultado.fold(
      (failure) =>
          emit(state.copyWith(descargando: false, mensaje: failure.message)),
      (bytes) => emit(
        state.copyWith(
          descargando: false,
          pdfDescargado: Uint8List.fromList(bytes),
          nombrePdf: 'reporte_diario_${_formatearFecha(fecha)}.pdf',
        ),
      ),
    );
  }

  Future<void> _onVistaPrevia(
    VistaPreviaSolicitada event,
    Emitter<ReportesDiariosState> emit,
  ) async {
    final fecha = state.fecha ?? _fechaPorDefecto();
    emit(state.copyWith(descargando: true, limpiarMensaje: true));

    final resultado = await _previsualizar.execute(_formatearFecha(fecha));

    resultado.fold(
      (failure) =>
          emit(state.copyWith(descargando: false, mensaje: failure.message)),
      (bytes) => emit(
        state.copyWith(
          descargando: false,
          pdfDescargado: Uint8List.fromList(bytes),
          nombrePdf: 'reporte_parcial_${_formatearFecha(fecha)}.pdf',
        ),
      ),
    );
  }

  Future<void> _onExportarPagos(
    PagosGastoComunExportados event,
    Emitter<ReportesDiariosState> emit,
  ) async {
    if (state.exportandoPagos) return;

    emit(state.copyWith(exportandoPagos: true, limpiarMensaje: true));

    final resultado = await _exportarPagos.execute(event.mes);
    final periodo = ExportarPagosGastoComunUseCase.periodoDe(event.mes);

    resultado.fold(
      (failure) => emit(
        state.copyWith(exportandoPagos: false, mensaje: failure.message),
      ),
      (bytes) => emit(
        state.copyWith(
          exportandoPagos: false,
          pdfDescargado: Uint8List.fromList(bytes),
          nombrePdf: 'pagos-gastos-comunes-$periodo.pdf',
        ),
      ),
    );
  }

  static DateTime _fechaPorDefecto() {
    final ahora = DateTime.now();
    return DateTime(
      ahora.year,
      ahora.month,
      ahora.day,
    ).subtract(const Duration(days: 1));
  }

  static String _formatearFecha(DateTime fecha) {
    final y = fecha.year.toString();
    final m = fecha.month.toString().padLeft(2, '0');
    final d = fecha.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
