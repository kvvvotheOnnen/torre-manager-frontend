import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/conserje.dart';
import '../repositories/conserjes_repository.dart';

class ListarConserjesUseCase {
  const ListarConserjesUseCase(this._repository);

  final ConserjesRepositoryInterface _repository;

  Future<Either<Failure, List<Conserje>>> call() => _repository.listar();
}
