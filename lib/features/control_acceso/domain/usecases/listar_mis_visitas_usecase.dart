import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/visita.dart';
import '../repositories/control_acceso_repository.dart';

class ListarMisVisitasUseCase {
  const ListarMisVisitasUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, List<Visita>>> call() {
    return _repository.listarMisVisitas();
  }
}
