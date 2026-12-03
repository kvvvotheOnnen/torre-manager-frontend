import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/conserje.dart';
import '../repositories/conserjes_repository.dart';

class VincularConserjeUseCase {
  const VincularConserjeUseCase(this._repository);

  final ConserjesRepositoryInterface _repository;

  Future<Either<Failure, Conserje>> call(String email) {
    return _repository.vincular(email);
  }
}
