import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/comunicados_repository.dart';

class EliminarComunicadoUseCase {
  const EliminarComunicadoUseCase(this._repository);

  final ComunicadosRepositoryInterface _repository;

  Future<Either<Failure, void>> call(String id) => _repository.eliminar(id);
}
