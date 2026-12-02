import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/unidad_con_ocupantes.dart';
import '../repositories/control_acceso_repository.dart';

class ListarUnidadesControlAccesoUseCase {
  const ListarUnidadesControlAccesoUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, List<UnidadConOcupantes>>> call() {
    return _repository.listarUnidades();
  }
}
