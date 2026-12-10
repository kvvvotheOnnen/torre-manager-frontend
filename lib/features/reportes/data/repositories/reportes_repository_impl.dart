import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/reporte_diario.dart';
import '../../domain/entities/reporte_pagos_guardado.dart';
import '../../domain/repositories/reportes_repository.dart';
import '../datasources/reportes_remote_data_source.dart';

class ReportesRepositoryImpl implements ReportesRepository {
  const ReportesRepositoryImpl(this._remoteDataSource);

  final ReportesRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<ReporteDiario>>> listar({String? fecha}) async {
    try {
      final dtos = await _remoteDataSource.listar(fecha: fecha);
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
  Future<Either<Failure, ReporteDiario>> generar(
    String fecha, {
    bool forzar = false,
  }) async {
    try {
      final dto = await _remoteDataSource.generar(fecha, forzar: forzar);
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
  Future<Either<Failure, List<int>>> descargar(String fecha) async {
    try {
      final bytes = await _remoteDataSource.descargar(fecha);
      return Right(bytes);
    } on ApiException catch (error) {
      return Left(_failureDesde(error));
    } on FormatException {
      return const Left(ServerFailure('El reporte no está disponible.'));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<int>>> previsualizar(String fecha) async {
    try {
      final bytes = await _remoteDataSource.previsualizar(fecha);
      return Right(bytes);
    } on ApiException catch (error) {
      return Left(_failureDesde(error));
    } on FormatException {
      return const Left(ServerFailure('La vista previa no está disponible.'));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<int>>> exportarPagosGastoComun(
    String periodo,
  ) async {
    try {
      final bytes = await _remoteDataSource.exportarPagosGastoComun(periodo);
      return Right(bytes);
    } on ApiException catch (error) {
      return Left(_failureDesde(error));
    } on FormatException {
      return const Left(ServerFailure('El reporte no está disponible.'));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<ReportePagosGuardado>>>
  listarPagosGuardados() async {
    try {
      final dtos = await _remoteDataSource.listarPagosGuardados();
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
  Future<Either<Failure, List<int>>> descargarPagoGuardado(
    String tipo,
    String clave,
  ) async {
    try {
      final bytes = await _remoteDataSource.descargarPagoGuardado(tipo, clave);
      return Right(bytes);
    } on ApiException catch (error) {
      return Left(_failureDesde(error));
    } on FormatException {
      return const Left(ServerFailure('El reporte no está disponible.'));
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

    if (data is Map) {
      final mensaje = data['message'];
      if (mensaje is String && mensaje.isNotEmpty) {
        return ServerFailure(mensaje);
      }
    }

    return const ServerFailure();
  }
}
