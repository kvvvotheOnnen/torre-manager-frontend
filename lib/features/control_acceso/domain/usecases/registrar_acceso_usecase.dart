import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/acceso.dart';
import '../repositories/control_acceso_repository.dart';

class RegistrarAccesoUseCase {
  const RegistrarAccesoUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, Acceso>> call({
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
    return _repository.registrarAcceso(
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
  }
}
