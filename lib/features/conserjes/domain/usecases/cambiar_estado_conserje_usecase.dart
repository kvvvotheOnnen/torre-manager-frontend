import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/conserje.dart';
import '../repositories/conserjes_repository.dart';

class CambiarEstadoConserjeUseCase {
  const CambiarEstadoConserjeUseCase(this._repository);

  final ConserjesRepositoryInterface _repository;

  Future<Either<Failure, Conserje>> call({
    required String id,
    required String estado,
  }) {
    return _repository.cambiarEstado(id: id, estado: estado);
  }
}
