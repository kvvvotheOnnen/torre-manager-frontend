import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/cambio_unidad_historial_dto.dart';
import '../models/ocupante_vinculado_dto.dart';
import '../models/residente_sin_unidad_dto.dart';
import '../models/unidad_con_ocupantes_dto.dart';

class CambioUnidadResidenteRemoteDataSource {
  const CambioUnidadResidenteRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<OcupanteVinculadoDto>> listarOcupantes() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.cambioUnidadOcupantesPath,
    );
    return _leerLista(
      response.data,
      'ocupantes',
      OcupanteVinculadoDto.fromJson,
    );
  }

  Future<List<UnidadConOcupantesDto>> listarUnidades() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.cambioUnidadUnidadesPath,
    );
    return _leerLista(
      response.data,
      'unidades',
      UnidadConOcupantesDto.fromJson,
    );
  }

  Future<List<ResidenteSinUnidadDto>> listarResidentesSinUnidad({
    required String email,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.cambioUnidadResidentesSinUnidadPath,
      queryParameters: {'email': email},
    );
    return _leerLista(
      response.data,
      'residentes',
      ResidenteSinUnidadDto.fromJson,
    );
  }

  Future<void> anexar({
    required String usuarioId,
    required String unidadPrincipalId,
    required String tipoVinculo,
  }) async {
    await _client.post<Map<String, dynamic>>(
      AppConfig.cambioUnidadAnexarPath,
      data: {
        'usuario_id': usuarioId,
        'unidad_principal_id': unidadPrincipalId,
        'tipo_vinculo': tipoVinculo,
      },
    );
  }

  Future<List<CambioUnidadHistorialDto>> listarHistorial({
    String? tipo,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.cambioUnidadHistorialPath,
      queryParameters: {'tipo': ?tipo},
    );
    return _leerLista(
      response.data,
      'cambios',
      CambioUnidadHistorialDto.fromJson,
    );
  }

  Future<void> mover({
    required String vinculoId,
    required String unidadPrincipalId,
  }) async {
    await _client.post<Map<String, dynamic>>(
      AppConfig.cambioUnidadMoverPath(vinculoId),
      data: {'unidad_principal_id': unidadPrincipalId},
    );
  }

  Future<void> liberar({required String unidadPrincipalId}) async {
    await _client.post<Map<String, dynamic>>(
      AppConfig.cambioUnidadLiberarPath(unidadPrincipalId),
    );
  }

  List<T> _leerLista<T>(
    Map<String, dynamic>? data,
    String clave,
    T Function(Map<String, dynamic>) parser,
  ) {
    final items = data?[clave] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map((item) => parser(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }
}
