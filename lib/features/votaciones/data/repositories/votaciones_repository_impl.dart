import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/votacion.dart';
import '../../domain/repositories/votaciones_repository.dart';
import '../datasources/votaciones_remote_data_source.dart';

class VotacionesRepositoryImpl implements VotacionesRepositoryInterface {
  const VotacionesRepositoryImpl(this._remoteDataSource);

  final VotacionesRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<Votacion>>> listar({
    required String filtro,
  }) async {
    try {
      final dtos = await _remoteDataSource.listar(filtro);
      return Right(dtos.map((dto) => dto.toEntity()).toList());
    } on ApiException catch (error) {
      return Left(_failureDesde(error));
    } on FormatException {
      return const Left(ServerFailure('Respuesta inesperada del servidor.'));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, Votacion>> crear({
    required String titulo,
    required String descripcion,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required List<String> opciones,
  }) async {
    try {
      final dto = await _remoteDataSource.crear(
        titulo: titulo,
        descripcion: descripcion,
        fechaInicio: fechaInicio,
        fechaFin: fechaFin,
        opciones: opciones,
      );
      return Right(dto.toEntity());
    } on ApiException catch (error) {
      return Left(_failureDesde(error));
    } on FormatException {
      return const Left(ServerFailure('Respuesta inesperada del servidor.'));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, Votacion>> votar({
    required String votacionId,
    required String opcionId,
  }) async {
    try {
      final dto = await _remoteDataSource.votar(
        votacionId: votacionId,
        opcionId: opcionId,
      );
      return Right(dto.toEntity());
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
        'Solo los propietarios pueden votar en esta votación.',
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
