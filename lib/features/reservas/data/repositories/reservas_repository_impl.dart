import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/bloqueo_reserva.dart';
import '../../domain/entities/espacio_reservable.dart';
import '../../domain/entities/pago_reserva_iniciado.dart';
import '../../domain/entities/reserva.dart';
import '../../domain/repositories/reservas_repository.dart';
import '../datasources/reservas_remote_data_source.dart';

class ReservasRepositoryImpl implements ReservasRepositoryInterface {
  const ReservasRepositoryImpl(this._remoteDataSource);

  final ReservasRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<EspacioReservable>>> listarEspacios() {
    return _ejecutar(
      () async {
        final dtos = await _remoteDataSource.listarEspacios();
        return dtos.map((dto) => dto.toEntity()).toList(growable: false);
      },
    );
  }

  @override
  Future<Either<Failure, EspacioReservable>> actualizarPrecioReferencia({
    required String espacioId,
    required int precioReferencia,
  }) {
    return _ejecutar(
      () async {
        final dto = await _remoteDataSource.actualizarPrecioReferencia(
          espacioId: espacioId,
          precioReferencia: precioReferencia,
        );
        return dto.toEntity();
      },
    );
  }

  @override
  Future<Either<Failure, CalendarioEspacio>> obtenerCalendario({
    required String espacioId,
    required int anio,
    required int mes,
  }) {
    return _ejecutar(
      () async {
        final dto = await _remoteDataSource.obtenerCalendario(
          espacioId: espacioId,
          anio: anio,
          mes: mes,
        );
        return dto.toEntity();
      },
    );
  }

  @override
  Future<Either<Failure, List<UnidadReservable>>> listarUnidades() {
    return _ejecutar(
      () async {
        final dtos = await _remoteDataSource.listarUnidades();
        return dtos.map((dto) => dto.toEntity()).toList(growable: false);
      },
    );
  }

  @override
  Future<Either<Failure, TerminosReserva>> obtenerTerminos() {
    return _ejecutar(
      () async {
        final dto = await _remoteDataSource.obtenerTerminos();
        return dto.toEntity();
      },
    );
  }

  @override
  Future<Either<Failure, List<Reserva>>> listarMisReservas() {
    return _ejecutar(
      () async {
        final dtos = await _remoteDataSource.listarMisReservas();
        return dtos.map((dto) => dto.toEntity()).toList(growable: false);
      },
    );
  }

  @override
  Future<Either<Failure, List<Reserva>>> listarReservas({String? estado}) {
    return _ejecutar(
      () async {
        final dtos = await _remoteDataSource.listarReservas(estado: estado);
        return dtos.map((dto) => dto.toEntity()).toList(growable: false);
      },
    );
  }

  @override
  Future<Either<Failure, Reserva>> crearReserva({
    required String instalacionExtraId,
    required String unidadPrincipalId,
    required DateTime fecha,
    required int cantidadPersonas,
    required String motivo,
    required String nombreResponsable,
    required bool aceptaTerminos,
  }) {
    return _ejecutar(
      () async {
        final dto = await _remoteDataSource.crear(
          instalacionExtraId: instalacionExtraId,
          unidadPrincipalId: unidadPrincipalId,
          fecha: fecha,
          cantidadPersonas: cantidadPersonas,
          motivo: motivo,
          nombreResponsable: nombreResponsable,
          aceptaTerminos: aceptaTerminos,
        );
        return dto.toEntity();
      },
    );
  }

  @override
  Future<Either<Failure, Reserva>> aprobarReserva(String id, {required int monto}) {
    return _ejecutar(
      () async => (await _remoteDataSource.aprobar(id, monto: monto)).toEntity(),
    );
  }

  @override
  Future<Either<Failure, PagoReservaIniciado>> iniciarPagoReserva(String id) {
    return _ejecutar(
      () async => (await _remoteDataSource.iniciarPago(id)).toEntity(),
    );
  }

  @override
  Future<Either<Failure, List<BloqueoReserva>>> listarBloqueos({
    String? espacioId,
    bool? activo,
  }) {
    return _ejecutar(
      () async {
        final dtos = await _remoteDataSource.listarBloqueos(
          espacioId: espacioId,
          activo: activo,
        );
        return dtos.map((dto) => dto.toEntity()).toList(growable: false);
      },
    );
  }

  @override
  Future<Either<Failure, BloqueoReserva>> bloquearDia({
    required String espacioId,
    required DateTime fecha,
    required String motivo,
  }) {
    return _ejecutar(
      () async => (await _remoteDataSource.bloquearDia(
        espacioId: espacioId,
        fecha: fecha,
        motivo: motivo,
      )).toEntity(),
    );
  }

  @override
  Future<Either<Failure, BloqueoReserva>> desbloquearDia(String id) {
    return _ejecutar(
      () async => (await _remoteDataSource.desbloquearDia(id)).toEntity(),
    );
  }

  @override
  Future<Either<Failure, Reserva>> rechazarReserva({
    required String id,
    required String motivo,
  }) {
    return _ejecutar(
      () async =>
          (await _remoteDataSource.rechazar(id: id, motivo: motivo)).toEntity(),
    );
  }

  @override
  Future<Either<Failure, Reserva>> cancelarReserva(String id) {
    return _ejecutar(
      () async => (await _remoteDataSource.cancelar(id)).toEntity(),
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
