import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/empleado_historial.dart';
import '../repositories/empleados_repository.dart';

class ListarHistorialEmpleadosUseCase {
  const ListarHistorialEmpleadosUseCase(this._repository);

  final EmpleadosRepository _repository;

  Future<Either<Failure, List<EmpleadoHistorial>>> call() {
    return _repository.listarHistorial();
  }
}
