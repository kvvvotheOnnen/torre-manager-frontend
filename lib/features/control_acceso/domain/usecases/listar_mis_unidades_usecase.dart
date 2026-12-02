import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/unidad_disponible.dart';
import '../repositories/control_acceso_repository.dart';

class ListarMisUnidadesUseCase {
  const ListarMisUnidadesUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, List<UnidadDisponible>>> call() {
    return _repository.listarMisUnidades();
  }
}
