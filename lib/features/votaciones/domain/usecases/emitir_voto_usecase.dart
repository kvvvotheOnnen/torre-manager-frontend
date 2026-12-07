import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/votacion.dart';
import '../repositories/votaciones_repository.dart';

class EmitirVotoUseCase {
  const EmitirVotoUseCase(this._repository);

  final VotacionesRepositoryInterface _repository;

  Future<Either<Failure, Votacion>> execute({
    required String votacionId,
    required String opcionId,
  }) {
    return _repository.votar(votacionId: votacionId, opcionId: opcionId);
  }
}
