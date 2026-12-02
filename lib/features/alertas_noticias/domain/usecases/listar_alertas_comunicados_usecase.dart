import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/comunicado.dart';
import '../repositories/comunicados_repository.dart';

class ListarAlertasComunicadosUseCase {
  const ListarAlertasComunicadosUseCase(this._repository);

  final ComunicadosRepositoryInterface _repository;

  Future<Either<Failure, List<Comunicado>>> call() =>
      _repository.listarAlertas();
}
