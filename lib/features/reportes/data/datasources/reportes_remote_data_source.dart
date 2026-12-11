import 'dart:typed_data';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/reporte_diario_dto.dart';
import '../models/reporte_pagos_guardado_dto.dart';
import '../models/unidad_reporte_dto.dart';

class ReportesRemoteDataSource {
  const ReportesRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<ReporteDiarioDto>> listar({String? fecha}) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.reportesDiariosPath,
      queryParameters: {if (fecha != null && fecha.isNotEmpty) 'fecha': fecha},
    );

    final items = response.data?['reportes'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map(
          (item) => ReporteDiarioDto.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<ReporteDiarioDto> generar(String fecha, {bool forzar = false}) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.reporteDiarioGenerarPath(fecha),
      data: {'forzar': forzar},
    );

    final reporte = response.data?['reporte'];
    if (reporte is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }

    return ReporteDiarioDto.fromJson(Map<String, dynamic>.from(reporte));
  }

  Future<Uint8List> previsualizar(String fecha) async {
    final response = await _client.getBytes(
      AppConfig.reporteDiarioVistaPreviaPath(fecha),
    );

    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const FormatException('La vista previa no contiene datos.');
    }

    return Uint8List.fromList(bytes);
  }

  Future<Uint8List> descargar(String fecha) async {
    final response = await _client.getBytes(
      AppConfig.reporteDiarioDescargarPath(fecha),
    );

    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const FormatException('El reporte no contiene datos.');
    }

    return Uint8List.fromList(bytes);
  }

  /// PDF de pagos de gasto común del período `AAAA-MM`.
  Future<Uint8List> exportarPagosGastoComun(String periodo) async {
    final response = await _client.getBytes(
      AppConfig.reportePagosGastoComunPath(periodo),
    );

    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const FormatException('El reporte no contiene datos.');
    }

    return Uint8List.fromList(bytes);
  }

  /// PDF de pagos guardados automáticamente (diarios y mensuales).
  Future<List<ReportePagosGuardadoDto>> listarPagosGuardados() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.reportesPagosGuardadosPath,
    );

    final items = response.data?['reportes'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map(
          (item) =>
              ReportePagosGuardadoDto.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<Uint8List> descargarPagoGuardado(String tipo, String clave) async {
    final response = await _client.getBytes(
      AppConfig.reportePagosGuardadoDescargarPath(tipo, clave),
    );

    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const FormatException('El reporte no contiene datos.');
    }

    return Uint8List.fromList(bytes);
  }

  /// Unidades del proyecto activo para elegir en los reportes por unidad.
  Future<List<UnidadReporteDto>> listarUnidadesGastoComun() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.reportesUnidadesGastoComunPath,
    );

    final items = response.data?['unidades'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map(
          (item) => UnidadReporteDto.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  /// PDF del historial de gasto común de una unidad entre dos meses `AAAA-MM`.
  Future<Uint8List> historialGastoComunUnidad(
    String unidadId, {
    required String desde,
    required String hasta,
  }) async {
    final response = await _client.getBytes(
      AppConfig.historialGastoComunUnidadPath(unidadId),
      queryParameters: {'desde': desde, 'hasta': hasta},
    );

    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const FormatException('El historial no contiene datos.');
    }

    return Uint8List.fromList(bytes);
  }
}
