import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/empleado.dart';
import '../../domain/entities/empleado_historial.dart';
import '../../domain/repositories/empleados_repository.dart';
import '../datasources/empleados_remote_data_source.dart';

class EmpleadosRepositoryImpl implements EmpleadosRepository {
  const EmpleadosRepositoryImpl(this._remoteDataSource);

  final EmpleadosRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<Empleado>>> listar() async {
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
  Future<Either<Failure, List<EmpleadoHistorial>>> listarHistorial() async {
    try {
      final dtos = await _remoteDataSource.listarHistorial();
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
  Future<Either<Failure, Empleado>> crear({
    required String nombreCompleto,
    required String ocupacion,
    required String rut,
    required String telefono,
    required String telefonoEmergencia,
  }) async {
    try {
      final dto = await _remoteDataSource.crear(
        nombreCompleto: nombreCompleto,
        ocupacion: ocupacion,
        rut: rut,
        telefono: telefono,
        telefonoEmergencia: telefonoEmergencia,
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
  Future<Either<Failure, Empleado>> actualizarSueldo({
    required String id,
    required int sueldoBruto,
  }) async {
    try {
      final dto = await _remoteDataSource.actualizarSueldo(
        id: id,
        sueldoBruto: sueldoBruto,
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
  Future<Either<Failure, void>> eliminar(String id) async {
    try {
      await _remoteDataSource.eliminar(id);
      return const Right(null);
    } on ApiException catch (error) {
      return Left(_failureDesde(error));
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
