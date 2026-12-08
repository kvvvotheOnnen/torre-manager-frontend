import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/metricas_operativas_dashboard.dart';
import '../../domain/entities/resumen_dashboard_residente.dart';
import '../../domain/repositories/metricas_dashboard_repository.dart';
import '../datasources/metricas_dashboard_remote_data_source.dart';

class MetricasDashboardRepositoryImpl implements MetricasDashboardRepository {
  const MetricasDashboardRepositoryImpl(this._dataSource);

  final MetricasDashboardRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, MetricasOperativasDashboard>>
  obtenerOperativas() async {
    try {
      final dto = await _dataSource.obtenerOperativas();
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
  Future<Either<Failure, ResumenDashboardResidente>>
  obtenerResumenResidente() async {
    try {
      final dto = await _dataSource.obtenerResumenResidente();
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

    if (data is Map) {
      final mensaje = data['message'];
      if (mensaje is String && mensaje.isNotEmpty) {
        return ServerFailure(mensaje);
      }
    }

    return const ServerFailure();
  }
}
