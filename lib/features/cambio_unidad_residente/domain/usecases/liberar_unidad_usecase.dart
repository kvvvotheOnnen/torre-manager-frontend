import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/cambio_unidad_residente_repository.dart';

class LiberarUnidadUseCase {
  const LiberarUnidadUseCase(this._repository);

  final CambioUnidadResidenteRepository _repository;

  Future<Either<Failure, void>> call({required String unidadPrincipalId}) {
    return _repository.liberar(unidadPrincipalId: unidadPrincipalId);
  }
}
