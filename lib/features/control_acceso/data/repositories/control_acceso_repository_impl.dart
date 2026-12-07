import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/acceso.dart';
import '../../domain/entities/configuracion_control_acceso.dart';
import '../../domain/entities/estacionamiento.dart';
import '../../domain/entities/unidad_con_ocupantes.dart';
import '../../domain/entities/unidad_disponible.dart';
import '../../domain/entities/visita.dart';
import '../../domain/repositories/control_acceso_repository.dart';
import '../datasources/control_acceso_remote_data_source.dart';

class ControlAccesoRepositoryImpl implements ControlAccesoRepositoryInterface {
  const ControlAccesoRepositoryImpl(this._remoteDataSource);

  final ControlAccesoRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<Visita>>> listarMisVisitas() {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarMisVisitas();
      return dtos.map((dto) => dto.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, Visita>> crearVisita({
    required String unidadPrincipalId,
    required String nombreVisitante,
    String? documento,
    String? telefono,
    required int cantidadPersonas,
    required DateTime fecha,
    required String horaDesde,
    required String horaHasta,
    required bool requiereEstacionamiento,
    String? patente,
    String? notas,
  }) {
    return _ejecutar(() async {
      final dto = await _remoteDataSource.crearVisita(
        unidadPrincipalId: unidadPrincipalId,
        nombreVisitante: nombreVisitante,
        documento: documento,
        telefono: telefono,
        cantidadPersonas: cantidadPersonas,
        fecha: fecha,
        horaDesde: horaDesde,
        horaHasta: horaHasta,
        requiereEstacionamiento: requiereEstacionamiento,
        patente: patente,
        notas: notas,
      );
      return dto.toEntity();
    });
  }

  @override
  Future<Either<Failure, Visita>> cancelarVisita(String id) {
    return _ejecutar(() async {
      final dto = await _remoteDataSource.cancelarVisita(id);
      return dto.toEntity();
    });
  }

  @override
  Future<Either<Failure, List<UnidadDisponible>>> listarMisUnidades() {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarMisUnidades();
      return dtos.map((dto) => dto.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, List<Visita>>> listarVisitasEsperadas() {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarVisitasEsperadas();
      return dtos.map((dto) => dto.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, List<Visita>>> listarVisitasPasadas() {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarVisitasPasadas();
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
  Future<Either<Failure, List<Acceso>>> listarBitacora({
    String? fecha,
    String? tipoPersona,
    bool? soloAbiertos,
  }) {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarBitacora(
        fecha: fecha,
        tipoPersona: tipoPersona,
        soloAbiertos: soloAbiertos,
      );
      return dtos.map((dto) => dto.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, List<Estacionamiento>>> listarEstacionamientos() {
    return _ejecutar(() async {
      final dtos = await _remoteDataSource.listarEstacionamientos();
      return dtos.map((dto) => dto.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, Acceso>> registrarAcceso({
    required String tipoPersona,
    String? visitaId,
    String? unidadPrincipalId,
    String? usuarioResidenteId,
    required String nombre,
    String? documento,
    String? patente,
    required bool usarEstacionamiento,
    String? estacionamientoId,
    String? observaciones,
  }) {
    return _ejecutar(() async {
      final dto = await _remoteDataSource.registrarAcceso(
        tipoPersona: tipoPersona,
        visitaId: visitaId,
        unidadPrincipalId: unidadPrincipalId,
        usuarioResidenteId: usuarioResidenteId,
        nombre: nombre,
        documento: documento,
        patente: patente,
        usarEstacionamiento: usarEstacionamiento,
        estacionamientoId: estacionamientoId,
        observaciones: observaciones,
      );
      return dto.toEntity();
    });
  }

  @override
  Future<Either<Failure, Acceso>> registrarSalida({
    required String id,
    required bool cerrarVehiculo,
  }) {
    return _ejecutar(() async {
      final dto = await _remoteDataSource.registrarSalida(
        id: id,
        cerrarVehiculo: cerrarVehiculo,
      );
      return dto.toEntity();
    });
  }

  @override
  Future<Either<Failure, ConfiguracionControlAcceso>> obtenerConfiguracion() {
    return _ejecutar(() async {
      final dto = await _remoteDataSource.obtenerConfiguracion();
      return dto.toEntity();
    });
  }

  @override
  Future<Either<Failure, ConfiguracionControlAcceso>> actualizarConfiguracion({
    required String horaLimite,
    required int minutosTolerancia,
  }) {
    return _ejecutar(() async {
      final dto = await _remoteDataSource.actualizarConfiguracion(
        horaLimite: horaLimite,
        minutosTolerancia: minutosTolerancia,
      );
      return dto.toEntity();
    });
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
