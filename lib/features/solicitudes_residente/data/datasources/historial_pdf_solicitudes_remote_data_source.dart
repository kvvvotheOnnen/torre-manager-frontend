import 'dart:typed_data';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/historial_pdf_solicitudes_dto.dart';

class HistorialPdfSolicitudesRemoteDataSource {
  const HistorialPdfSolicitudesRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<HistorialPdfSolicitudesDto>> listar({String? tipo}) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.historialPdfSolicitudesPath,
      queryParameters: {'tipo': ?tipo},
    );

    final items = response.data?['reportes'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map(
          (item) => HistorialPdfSolicitudesDto.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<HistorialPdfSolicitudesDto> recuperar(
    String tipo,
    String clave,
  ) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.historialPdfSolicitudesRecuperarPath(tipo, clave),
    );

    final reporte = response.data?['reporte'];
    if (reporte is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }

    return HistorialPdfSolicitudesDto.fromJson(
      Map<String, dynamic>.from(reporte),
    );
  }

  Future<Uint8List> descargar(String tipo, String clave) {
    return _bytes(AppConfig.historialPdfSolicitudesDescargarPath(tipo, clave));
  }

  /// PDF parcial con los movimientos de hoy; el servidor no lo guarda.
  Future<Uint8List> vistaPrevia() {
    return _bytes(AppConfig.historialPdfSolicitudesVistaPreviaPath);
  }

  Future<Uint8List> _bytes(String path) async {
    final response = await _client.getBytes(path);

    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const FormatException('El PDF no contiene datos.');
    }

    return Uint8List.fromList(bytes);
  }
}
