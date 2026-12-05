import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/empleado.dart';
import '../repositories/empleados_repository.dart';

class ActualizarSueldoEmpleadoUseCase {
  const ActualizarSueldoEmpleadoUseCase(this._repository);

  final EmpleadosRepository _repository;

  Future<Either<Failure, Empleado>> call({
    required String id,
    required int sueldoBruto,
  }) {
    return _repository.actualizarSueldo(id: id, sueldoBruto: sueldoBruto);
  }
}
