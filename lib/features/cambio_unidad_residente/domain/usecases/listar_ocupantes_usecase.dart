import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/ocupante_vinculado.dart';
import '../repositories/cambio_unidad_residente_repository.dart';

class ListarOcupantesUseCase {
  const ListarOcupantesUseCase(this._repository);

  final CambioUnidadResidenteRepository _repository;

  Future<Either<Failure, List<OcupanteVinculado>>> call() {
    return _repository.listarOcupantes();
  }
}
