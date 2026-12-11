import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/historial_paqueteria.dart';
import '../../domain/repositories/historial_paqueteria_repository.dart';
import '../datasources/historial_paqueteria_remote_data_source.dart';

class HistorialPaqueteriaRepositoryImpl
    implements HistorialPaqueteriaRepository {
  const HistorialPaqueteriaRepositoryImpl(this._remoteDataSource);

  final HistorialPaqueteriaRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<HistorialPaqueteriaGuardado>>> listar({
    TipoHistorialPaqueteria? tipo,
  }) {
    return _intentar(() async {
      final dtos = await _remoteDataSource.listar(tipo: tipo?.name);
      return dtos.map((dto) => dto.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, HistorialPaqueteriaGuardado>> recuperar(
    TipoHistorialPaqueteria tipo,
    String clave,
  ) {
    return _intentar(
      () async =>
          (await _remoteDataSource.recuperar(tipo.name, clave)).toEntity(),
    );
  }

  @override
  Future<Either<Failure, List<int>>> descargar(
    TipoHistorialPaqueteria tipo,
    String clave,
  ) {
    return _intentar(
      () => _remoteDataSource.descargar(tipo.name, clave),
      noDisponible: 'El reporte no está disponible.',
    );
  }

  @override
  Future<Either<Failure, List<int>>> vistaPrevia() {
    return _intentar(
      _remoteDataSource.vistaPrevia,
      noDisponible: 'La vista previa no está disponible.',
    );
  }

  Future<Either<Failure, T>> _intentar<T>(
    Future<T> Function() accion, {
    String noDisponible = 'Respuesta inesperada del servidor.',
  }) async {
    try {
      return Right(await accion());
    } on ApiException catch (error) {
      return Left(_failureDesde(error));
    } on FormatException {
      return Left(ServerFailure(noDisponible));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  Failure _failureDesde(ApiException error) {
    if (error.statusCode == 401) {
      return const AuthenticationFailure();
    }

    if (error.statusCode == 403) {
      return const ServerFailure(
        'No tienes permisos para realizar esta acción.',
      );
    }

    if (error.statusCode == 404) {
      return const ServerFailure('El reporte no existe.');
    }

    final data = error.data;
    if (data is Map) {
      final mensaje = data['message'];
      if (mensaje is String && mensaje.isNotEmpty) {
        return ServerFailure(mensaje);
      }
    }

    return const ServerFailure();
  }
}
