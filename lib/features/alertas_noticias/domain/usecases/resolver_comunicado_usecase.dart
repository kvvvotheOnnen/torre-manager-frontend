import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/comunicado.dart';
import '../repositories/comunicados_repository.dart';

class ResolverComunicadoUseCase {
  const ResolverComunicadoUseCase(this._repository);

  final ComunicadosRepositoryInterface _repository;

  Future<Either<Failure, Comunicado>> call(String id) =>
      _repository.resolver(id);
}
