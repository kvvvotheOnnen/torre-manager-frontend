import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/network/dio_client.dart';
import 'package:torre_manager_frontend/core/storage/token_storage.dart';
import 'package:torre_manager_frontend/core/tenant/proyecto_activo_store.dart';

class _MemoriaTokenStorage implements TokenStorage {
  _MemoriaTokenStorage(this.token);

  String? token;

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async {
    token = null;
  }
}

class _ProyectoActivoNulo implements ProyectoActivoStore {
  @override
  Future<void> saveProyectoId(String proyectoId) async {}

  @override
  Future<String?> readProyectoId() async => null;

  @override
  Future<void> clear() async {}
}

class _RespuestaFija implements HttpClientAdapter {
  _RespuestaFija(this.statusCode);

  final int statusCode;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      '{"message":"No autorizado"}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

DioClient _clienteCon(_MemoriaTokenStorage storage) {
  final dio = Dio()..httpClientAdapter = _RespuestaFija(401);

  return DioClient(storage, _ProyectoActivoNulo(), dio: dio);
}

void main() {
  test('un 401 con token limpia la sesión y notifica', () async {
    final storage = _MemoriaTokenStorage('token-vigente');
    final client = _clienteCon(storage);
    var avisos = 0;
    client.onUnauthorized = () => avisos++;

    await expectLater(
      client.dio.get<dynamic>('/api/user'),
      throwsA(isA<DioException>()),
    );

    expect(storage.token, isNull);
    expect(avisos, 1);
  });

  test('un 401 en logout o sin token no dispara la notificación', () async {
    final storage = _MemoriaTokenStorage('token-vigente');
    final client = _clienteCon(storage);
    var avisos = 0;
    client.onUnauthorized = () => avisos++;

    await expectLater(
      client.dio.post<dynamic>('/api/logout'),
      throwsA(isA<DioException>()),
    );

    expect(storage.token, 'token-vigente');
    expect(avisos, 0);

    storage.token = null;

    await expectLater(
      client.dio.get<dynamic>('/api/user'),
      throwsA(isA<DioException>()),
    );

    expect(avisos, 0);
  });
}
