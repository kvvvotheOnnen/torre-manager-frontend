import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/multa_unidad.dart';
import '../repositories/gastos_comunes_repository.dart';

class ListarMultasGastoComunUseCase {
  const ListarMultasGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, List<MultaUnidad>>> execute() {
    return _repository.listarMultas();
  }
}
