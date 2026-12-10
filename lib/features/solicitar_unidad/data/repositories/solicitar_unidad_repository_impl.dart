import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../../registro_residente/domain/entities/registro_residente.dart';
import '../../domain/entities/solicitud_unidad.dart';
import '../../domain/repositories/solicitar_unidad_repository.dart';
import '../datasources/solicitar_unidad_remote_data_source.dart';
import '../models/solicitud_unidad_dto.dart';

class SolicitarUnidadRepositoryImpl implements SolicitarUnidadRepository {
  const SolicitarUnidadRepositoryImpl(this._remoteDataSource);

  final SolicitarUnidadRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<ProyectoRegistro>>> listarProyectos() async {
    try {
      final dtos = await _remoteDataSource.listarProyectos();
      return Right(dtos.map((dto) => dto.toEntity()).toList());
    } on ApiException catch (error) {
      return Left(_failure(error));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<UnidadRegistro>>> listarUnidadesDisponibles(
    String proyectoId,
    TipoVinculoRegistro tipo,
  ) async {
    try {
      final dtos = await _remoteDataSource.listarUnidadesDisponibles(
        proyectoId,
        tipoVinculoApi(tipo),
      );
      return Right(dtos.map((dto) => dto.toEntity()).toList());
    } on ApiException catch (error) {
      return Left(_failure(error));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, String>> solicitar(SolicitudUnidad solicitud) async {
    try {
      final mensaje = await _remoteDataSource.solicitar(
        SolicitudUnidadDTO.fromEntity(solicitud),
      );
      return Right(mensaje);
    } on ApiException catch (error) {
      return Left(_failure(error));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  Failure _failure(ApiException error) {
    final statusCode = error.statusCode;
    final data = error.data;
    final mensaje = data is Map<String, dynamic> && data['message'] is String
        ? data['message'] as String
        : null;

    if (statusCode == 401) return const AuthenticationFailure();
    if (statusCode == 403) {
      return ServerFailure(
        mensaje ?? 'Solo un propietario puede solicitar otra unidad.',
      );
    }
    if (statusCode == 404 || statusCode == 409 || statusCode == 422) {
      return ServerFailure(mensaje ?? 'No fue posible enviar la solicitud.');
    }
    return const ServerFailure();
  }
}
