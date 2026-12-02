import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/adjunto_comunicado.dart';
import '../../domain/entities/tipo_comunicado.dart';
import '../models/comunicado_dto.dart';

class ComunicadosRemoteDataSource {
  const ComunicadosRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<ComunicadoDto>> listarAlertas() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.comunicadosActivosPath,
    );
    return _leerLista(response.data, 'alertas');
  }

  Future<List<ComunicadoDto>> listarNoticias({
    CategoriaComunicado? categoria,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.comunicadosNoticiasPath,
      queryParameters: {'categoria': ?categoria?.valor},
    );
    return _leerLista(response.data, 'noticias');
  }

  Future<List<ComunicadoDto>> listarHistorial() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.comunicadosHistorialPath,
    );
    return _leerLista(response.data, 'comunicados');
  }

  Future<ComunicadoDto> crear({
    required TipoComunicado tipo,
    required String titulo,
    required String mensaje,
    required CategoriaComunicado categoria,
    required DestinatariosComunicado destinatarios,
    AdjuntoComunicado? adjunto,
  }) async {
    final formulario = FormData();
    formulario.fields
      ..add(MapEntry('tipo', tipo.valor))
      ..add(MapEntry('titulo', titulo))
      ..add(MapEntry('mensaje', mensaje))
      ..add(MapEntry('categoria', categoria.valor))
      ..add(MapEntry('destinatarios', destinatarios.valor));

    if (adjunto != null) {
      formulario.files.add(
        MapEntry(
          'archivo',
          MultipartFile.fromBytes(adjunto.bytes, filename: adjunto.nombre),
        ),
      );
    }

    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.comunicadosAdminPath,
      data: formulario,
    );
    return _leerComunicado(response.data);
  }

  Future<ComunicadoDto> resolver(String id) async {
    final response = await _client.patch<Map<String, dynamic>>(
      AppConfig.comunicadoResolverPath(id),
    );
    return _leerComunicado(response.data);
  }

  Future<void> eliminar(String id) async {
    await _client.delete<void>(AppConfig.comunicadoEliminarPath(id));
  }

  List<ComunicadoDto> _leerLista(Map<String, dynamic>? data, String clave) {
    final items = data?[clave];
    if (items is! List) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return items
        .whereType<Map>()
        .map((item) => ComunicadoDto.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  ComunicadoDto _leerComunicado(Map<String, dynamic>? data) {
    final comunicado = data?['comunicado'];
    if (comunicado is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return ComunicadoDto.fromJson(Map<String, dynamic>.from(comunicado));
  }
}
