import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/multa_unidad.dart';
import '../repositories/gastos_comunes_repository.dart';

class ListarHistorialMultasGastoComunUseCase {
  const ListarHistorialMultasGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, List<MultaUnidad>>> execute() {
    return _repository.listarHistorialMultas();
  }
}
