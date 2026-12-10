import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../../registro_residente/data/models/registro_residente_dto.dart';
import '../models/solicitud_unidad_dto.dart';

class SolicitarUnidadRemoteDataSource {
  const SolicitarUnidadRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<ProyectoRegistroDTO>> listarProyectos() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.solicitudUnidadProyectosPath,
    );

    return (response.data?['proyectos'] as List<dynamic>? ?? const [])
        .map((e) => ProyectoRegistroDTO.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<UnidadRegistroDTO>> listarUnidadesDisponibles(
    String proyectoId,
    String tipo,
  ) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.solicitudUnidadUnidadesPath(proyectoId),
      queryParameters: {'tipo': tipo},
    );

    return (response.data?['unidades'] as List<dynamic>? ?? const [])
        .map((e) => UnidadRegistroDTO.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<String> solicitar(SolicitudUnidadDTO solicitud) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.solicitudUnidadPath,
      data: solicitud.toJson(),
    );

    return (response.data?['message'] ?? 'Solicitud enviada.') as String;
  }
}
