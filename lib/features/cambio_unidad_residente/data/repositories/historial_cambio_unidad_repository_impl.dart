import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/historial_cambio_unidad.dart';
import '../../domain/repositories/historial_cambio_unidad_repository.dart';
import '../datasources/historial_cambio_unidad_remote_data_source.dart';

class HistorialCambioUnidadRepositoryImpl
    implements HistorialCambioUnidadRepository {
  const HistorialCambioUnidadRepositoryImpl(this._remoteDataSource);

  final HistorialCambioUnidadRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<HistorialCambioUnidadGuardado>>> listar({
    TipoHistorialCambioUnidad? tipo,
  }) {
    return _intentar(() async {
      final dtos = await _remoteDataSource.listar(tipo: tipo?.name);
      return dtos.map((dto) => dto.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, HistorialCambioUnidadGuardado>> recuperar(
    TipoHistorialCambioUnidad tipo,
    String clave,
  ) {
    return _intentar(
      () async =>
          (await _remoteDataSource.recuperar(tipo.name, clave)).toEntity(),
    );
  }

  @override
  Future<Either<Failure, List<int>>> descargar(
    TipoHistorialCambioUnidad tipo,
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
