import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/boleta_gasto_comun.dart';
import '../../domain/entities/cambio_gasto_comun.dart';
import '../../domain/entities/configuracion_gasto_comun.dart';
import '../../domain/entities/estado_cuenta_gasto_comun.dart';
import '../../domain/entities/metricas_gasto_comun.dart';
import '../../domain/entities/multa_unidad.dart';
import '../../domain/entities/pago_gasto_comun.dart';
import '../../domain/entities/pago_iniciado_gasto_comun.dart';
import '../../domain/entities/periodo_gasto_comun.dart';
import '../../domain/entities/unidad_multa.dart';
import '../../domain/repositories/gastos_comunes_repository.dart';
import '../datasources/gastos_comunes_remote_data_source.dart';

class GastosComunesRepositoryImpl implements GastosComunesRepository {
  const GastosComunesRepositoryImpl(this._remoteDataSource);

  final GastosComunesRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, ConfiguracionGastoComun>>
  obtenerConfiguracion() async {
    try {
      final dto = await _remoteDataSource.obtenerConfiguracion();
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
  Future<Either<Failure, ConfiguracionGastoComun>> guardarConfiguracion({
    required int diaGeneracion,
    int diaCorte = 27,
    required double tasaFondoReserva,
    required double tasaInteresMora,
    required double tarifaM3AguaCaliente,
    required List<({String? clasificacionId, double alicuota})> tarifas,
  }) async {
    try {
      final dto = await _remoteDataSource.guardarConfiguracion(
        diaGeneracion: diaGeneracion,
        diaCorte: diaCorte,
        tasaFondoReserva: tasaFondoReserva,
        tasaInteresMora: tasaInteresMora,
        tarifaM3AguaCaliente: tarifaM3AguaCaliente,
        tarifas: tarifas,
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
  Future<Either<Failure, PeriodoGastoComun>> obtenerPeriodo(
    String periodo,
  ) async {
    try {
      final dto = await _remoteDataSource.obtenerPeriodo(periodo);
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
  Future<Either<Failure, PeriodoGastoComun>> guardarPeriodo(
    String periodo, {
    required int totalGastosOrdinarios,
    required int totalGastosExtraordinarios,
  }) async {
    try {
      final dto = await _remoteDataSource.guardarPeriodo(
        periodo,
        totalGastosOrdinarios: totalGastosOrdinarios,
        totalGastosExtraordinarios: totalGastosExtraordinarios,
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
  Future<Either<Failure, PeriodoGastoComun>> generarPeriodo(
    String periodo,
  ) async {
    try {
      final dto = await _remoteDataSource.generarPeriodo(periodo);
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
  Future<Either<Failure, List<CambioGastoComun>>> listarHistorial() async {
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
  Future<Either<Failure, List<BoletaGastoComun>>> listarBoletas() async {
    try {
      final dtos = await _remoteDataSource.listarBoletas();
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
  Future<Either<Failure, MetricasGastoComun>> obtenerMetricas({
    String? periodo,
  }) async {
    try {
      final dto = await _remoteDataSource.obtenerMetricas(periodo: periodo);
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
  Future<Either<Failure, EstadoCuentaGastoComun>> obtenerEstadoCuenta() async {
    try {
      final dto = await _remoteDataSource.obtenerEstadoCuenta();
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
  Future<Either<Failure, PagoIniciadoGastoComun>> iniciarPago(
    String boletaId, {
    bool incluirMultas = false,
  }) async {
    try {
      final dto = await _remoteDataSource.iniciarPago(
        boletaId,
        incluirMultas: incluirMultas,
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
  Future<Either<Failure, List<UnidadMulta>>> listarUnidadesMulta({
    String? busqueda,
  }) async {
    try {
      final dtos = await _remoteDataSource.listarUnidadesMulta(
        busqueda: busqueda,
      );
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
  Future<Either<Failure, List<MultaUnidad>>> listarMultas() async {
    try {
      final dtos = await _remoteDataSource.listarMultas();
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
  Future<Either<Failure, List<MultaUnidad>>> listarHistorialMultas() async {
    try {
      final dtos = await _remoteDataSource.listarHistorialMultas();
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
  Future<Either<Failure, MultaUnidad>> crearMulta({
    required String unidadPrincipalId,
    required int monto,
    required String motivo,
  }) async {
    try {
      final dto = await _remoteDataSource.crearMulta(
        unidadPrincipalId: unidadPrincipalId,
        monto: monto,
        motivo: motivo,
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
  Future<Either<Failure, void>> eliminarMulta(String multaId) async {
    try {
      await _remoteDataSource.eliminarMulta(multaId);
      return const Right(null);
    } on ApiException catch (error) {
      return Left(_failureDesde(error));
    } on FormatException {
      return const Left(ServerFailure('Respuesta inesperada del servidor.'));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<PagoGastoComun>>> listarPagosAdmin({
    String? periodo,
    String? estado,
  }) async {
    try {
      final dtos = await _remoteDataSource.listarPagosAdmin(
        periodo: periodo,
        estado: estado,
      );
      return Right(dtos.map((dto) => dto.toEntity()).toList());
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
