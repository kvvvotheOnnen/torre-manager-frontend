import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/conserje.dart';
import '../../domain/repositories/conserjes_repository.dart';
import '../datasources/conserjes_remote_data_source.dart';

class ConserjesRepositoryImpl implements ConserjesRepositoryInterface {
  const ConserjesRepositoryImpl(this._remoteDataSource);

  final ConserjesRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<Conserje>>> listar() async {
    try {
      final dtos = await _remoteDataSource.listar();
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
  Future<Either<Failure, Conserje>> crear({
    required String nombre,
    required String email,
    required String password,
    required String rut,
  }) async {
    try {
      final dto = await _remoteDataSource.crear(
        nombre: nombre,
        email: email,
        password: password,
        rut: rut,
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
  Future<Either<Failure, Conserje>> vincular(String email) async {
    try {
      final dto = await _remoteDataSource.vincular(email);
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
  Future<Either<Failure, Conserje>> cambiarEstado({
    required String id,
    required String estado,
  }) async {
    try {
      final dto = await _remoteDataSource.cambiarEstado(id: id, estado: estado);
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
