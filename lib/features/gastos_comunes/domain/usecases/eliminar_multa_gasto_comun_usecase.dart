import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/gastos_comunes_repository.dart';

class EliminarMultaGastoComunUseCase {
  const EliminarMultaGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, void>> execute(String multaId) {
    return _repository.eliminarMulta(multaId);
  }
}
