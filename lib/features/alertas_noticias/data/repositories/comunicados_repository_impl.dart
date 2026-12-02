import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/adjunto_comunicado.dart';
import '../../domain/entities/comunicado.dart';
import '../../domain/entities/tipo_comunicado.dart';
import '../../domain/repositories/comunicados_repository.dart';
import '../datasources/comunicados_remote_data_source.dart';

class ComunicadosRepositoryImpl implements ComunicadosRepositoryInterface {
  const ComunicadosRepositoryImpl(this._remoteDataSource);

  final ComunicadosRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<Comunicado>>> listarAlertas() {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarAlertas();
      return dtos.map((dto) => dto.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, List<Comunicado>>> listarNoticias({
    CategoriaComunicado? categoria,
  }) {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarNoticias(categoria: categoria);
      return dtos.map((dto) => dto.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, List<Comunicado>>> listarHistorial() {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarHistorial();
      return dtos.map((dto) => dto.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, Comunicado>> crear({
    required TipoComunicado tipo,
    required String titulo,
    required String mensaje,
    required CategoriaComunicado categoria,
    required DestinatariosComunicado destinatarios,
    AdjuntoComunicado? adjunto,
  }) {
    return _ejecutar(() async {
      final dto = await _remoteDataSource.crear(
        tipo: tipo,
        titulo: titulo,
        mensaje: mensaje,
        categoria: categoria,
        destinatarios: destinatarios,
        adjunto: adjunto,
      );
      return dto.toEntity();
    });
  }

  @override
  Future<Either<Failure, Comunicado>> resolver(String id) {
    return _ejecutar(() async {
      final dto = await _remoteDataSource.resolver(id);
      return dto.toEntity();
    });
  }

  @override
  Future<Either<Failure, void>> eliminar(String id) {
    return _ejecutar(() async {
      await _remoteDataSource.eliminar(id);
    });
  }

  Future<Either<Failure, T>> _ejecutar<T>(Future<T> Function() accion) async {
    try {
      return Right(await accion());
    } on ApiException catch (error) {
      return Left(_failureDesde(error));
    } on FormatException {
      return const Left(ServerFailure('Respuesta inesperada del servidor.'));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  Failure _failureDesde(ApiException error) {
    final statusCode = error.statusCode;
    final data = error.data;

    if (statusCode == 401) {
      return const AuthenticationFailure();
    }

    if (statusCode == 403) {
      return const ServerFailure(
        'No tienes permisos para realizar esta acción.',
      );
    }

    if ((statusCode == 404 || statusCode == 409 || statusCode == 422) &&
        data is Map) {
      final mensaje = data['message'];
      if (mensaje is String && mensaje.isNotEmpty) {
        return ServerFailure(mensaje);
      }
    }

    return const ServerFailure();
  }
}
