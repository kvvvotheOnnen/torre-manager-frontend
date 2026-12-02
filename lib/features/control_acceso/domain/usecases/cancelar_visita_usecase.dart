import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/visita.dart';
import '../repositories/control_acceso_repository.dart';

class CancelarVisitaUseCase {
  const CancelarVisitaUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, Visita>> call(String id) {
    return _repository.cancelarVisita(id);
  }
}
