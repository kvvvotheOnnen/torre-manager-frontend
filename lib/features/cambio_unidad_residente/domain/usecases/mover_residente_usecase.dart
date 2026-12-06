import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/cambio_unidad_residente_repository.dart';

class MoverResidenteUseCase {
  const MoverResidenteUseCase(this._repository);

  final CambioUnidadResidenteRepository _repository;

  Future<Either<Failure, void>> call({
    required String vinculoId,
    required String unidadPrincipalId,
  }) {
    return _repository.mover(
      vinculoId: vinculoId,
      unidadPrincipalId: unidadPrincipalId,
    );
  }
}
