import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/unidad_con_ocupantes.dart';
import '../repositories/cambio_unidad_residente_repository.dart';

class ListarUnidadesCambioUnidadUseCase {
  const ListarUnidadesCambioUnidadUseCase(this._repository);

  final CambioUnidadResidenteRepository _repository;

  Future<Either<Failure, List<UnidadConOcupantes>>> call() {
    return _repository.listarUnidades();
  }
}
