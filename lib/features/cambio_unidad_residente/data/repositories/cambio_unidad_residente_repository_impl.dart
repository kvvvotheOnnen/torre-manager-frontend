import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/cambio_unidad_historial.dart';
import '../../domain/entities/ocupante_vinculado.dart';
import '../../domain/entities/residente_sin_unidad.dart';
import '../../domain/entities/unidad_con_ocupantes.dart';
import '../../domain/repositories/cambio_unidad_residente_repository.dart';
import '../datasources/cambio_unidad_residente_remote_data_source.dart';

class CambioUnidadResidenteRepositoryImpl
    implements CambioUnidadResidenteRepository {
  const CambioUnidadResidenteRepositoryImpl(this._remoteDataSource);

  final CambioUnidadResidenteRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<OcupanteVinculado>>> listarOcupantes() {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarOcupantes();
      return dtos.map((dto) => dto.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, List<UnidadConOcupantes>>> listarUnidades() {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarUnidades();
      return dtos.map((dto) => dto.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, List<CambioUnidadHistorial>>> listarHistorial({
    String? tipo,
  }) {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarHistorial(tipo: tipo);
      return dtos.map((dto) => dto.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, List<ResidenteSinUnidad>>> listarResidentesSinUnidad({
    required String email,
  }) {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarResidentesSinUnidad(
        email: email,
      );
      return dtos.map((dto) => dto.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, void>> anexar({
    required String usuarioId,
    required String unidadPrincipalId,
    required String tipoVinculo,
  }) {
    return _ejecutar(
      () => _remoteDataSource.anexar(
        usuarioId: usuarioId,
        unidadPrincipalId: unidadPrincipalId,
        tipoVinculo: tipoVinculo,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> mover({
    required String vinculoId,
    required String unidadPrincipalId,
  }) {
    return _ejecutar(
      () => _remoteDataSource.mover(
        vinculoId: vinculoId,
        unidadPrincipalId: unidadPrincipalId,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> liberar({required String unidadPrincipalId}) {
    return _ejecutar(
      () => _remoteDataSource.liberar(unidadPrincipalId: unidadPrincipalId),
    );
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
