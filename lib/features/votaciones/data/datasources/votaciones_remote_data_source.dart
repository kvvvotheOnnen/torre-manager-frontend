import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/votacion_dto.dart';

class VotacionesRemoteDataSource {
  const VotacionesRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<VotacionDto>> listar(String filtro) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.votacionesPath,
      queryParameters: {'estado': filtro},
    );

    final items = response.data?['votaciones'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map((item) => VotacionDto.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<VotacionDto> crear({
    required String titulo,
    required String descripcion,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required List<String> opciones,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.votacionesPath,
      data: {
        'titulo': titulo,
        'descripcion': descripcion,
        'fecha_inicio': _fecha(fechaInicio),
        'fecha_fin': _fecha(fechaFin),
        'opciones': opciones,
      },
    );

    return _leerVotacion(response.data);
  }

  Future<VotacionDto> votar({
    required String votacionId,
    required String opcionId,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.votacionVotoPath(votacionId),
      data: {'opcion_id': int.tryParse(opcionId) ?? opcionId},
    );

    return _leerVotacion(response.data);
  }

  VotacionDto _leerVotacion(Map<String, dynamic>? data) {
    final votacion = data?['votacion'];

    if (votacion is! Map) {
      throw const FormatException('Respuesta de votación inválida.');
    }

    return VotacionDto.fromJson(Map<String, dynamic>.from(votacion));
  }

  String _fecha(DateTime fecha) {
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '${fecha.year}-$mes-$dia';
  }
}
