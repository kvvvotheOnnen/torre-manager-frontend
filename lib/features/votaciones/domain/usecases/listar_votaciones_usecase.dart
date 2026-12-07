import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/votacion.dart';
import '../repositories/votaciones_repository.dart';

class ListarVotacionesUseCase {
  const ListarVotacionesUseCase(this._repository);

  final VotacionesRepositoryInterface _repository;

  Future<Either<Failure, List<Votacion>>> execute(String filtro) {
    return _repository.listar(filtro: filtro);
  }
}
