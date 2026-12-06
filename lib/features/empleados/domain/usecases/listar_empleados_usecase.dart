import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/empleado.dart';
import '../repositories/empleados_repository.dart';

class ListarEmpleadosUseCase {
  const ListarEmpleadosUseCase(this._repository);

  final EmpleadosRepository _repository;

  Future<Either<Failure, List<Empleado>>> call() => _repository.listar();
}
