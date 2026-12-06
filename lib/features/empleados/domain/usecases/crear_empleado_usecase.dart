import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/empleado.dart';
import '../repositories/empleados_repository.dart';

class CrearEmpleadoUseCase {
  const CrearEmpleadoUseCase(this._repository);

  final EmpleadosRepository _repository;

  Future<Either<Failure, Empleado>> call({
    required String nombreCompleto,
    required String ocupacion,
    required String rut,
    required String telefono,
    required String telefonoEmergencia,
  }) {
    return _repository.crear(
      nombreCompleto: nombreCompleto,
      ocupacion: ocupacion,
      rut: rut,
      telefono: telefono,
      telefonoEmergencia: telefonoEmergencia,
    );
  }
}
