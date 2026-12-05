import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/empleados_repository.dart';

class EliminarEmpleadoUseCase {
  const EliminarEmpleadoUseCase(this._repository);

  final EmpleadosRepository _repository;

  Future<Either<Failure, void>> call(String id) => _repository.eliminar(id);
}
