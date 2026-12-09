import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/visita.dart';
import '../repositories/control_acceso_repository.dart';

class ListarVisitasPasadasUseCase {
  const ListarVisitasPasadasUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, List<Visita>>> call() {
    return _repository.listarVisitasPasadas();
  }
}
