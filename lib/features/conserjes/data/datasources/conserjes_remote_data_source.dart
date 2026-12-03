import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/conserje_dto.dart';

class ConserjesRemoteDataSource {
  const ConserjesRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<ConserjeDto>> listar() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.adminConserjesPath,
    );

    final items = (response.data?['conserjes'] as List<dynamic>?) ?? const [];
    return items
        .whereType<Map>()
        .map((item) => ConserjeDto.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<ConserjeDto> crear({
    required String nombre,
    required String email,
    required String password,
    required String rut,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.adminConserjesPath,
      data: {
        'nombre': nombre,
        'email': email,
        'password': password,
        'rut': rut,
      },
    );

    return _leerConserje(response.data);
  }

  Future<ConserjeDto> vincular(String email) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.adminConserjesVincularPath,
      data: {'email': email},
    );

    return _leerConserje(response.data);
  }

  Future<ConserjeDto> cambiarEstado({
    required String id,
    required String estado,
  }) async {
    final response = await _client.patch<Map<String, dynamic>>(
      AppConfig.adminConserjeEstadoPath(id),
      data: {'estado': estado},
    );

    return _leerConserje(response.data);
  }

  ConserjeDto _leerConserje(Map<String, dynamic>? data) {
    final conserje = data?['conserje'];
    if (conserje is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }

    return ConserjeDto.fromJson(Map<String, dynamic>.from(conserje));
  }
}
