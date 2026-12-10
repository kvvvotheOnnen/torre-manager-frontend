import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/cambio_unidad_residente_repository.dart';

class AnexarResidenteUseCase {
  const AnexarResidenteUseCase(this._repository);

  final CambioUnidadResidenteRepository _repository;

  Future<Either<Failure, void>> call({
    required String usuarioId,
    required String unidadPrincipalId,
    required String tipoVinculo,
  }) {
    return _repository.anexar(
      usuarioId: usuarioId,
      unidadPrincipalId: unidadPrincipalId,
      tipoVinculo: tipoVinculo,
    );
  }
}
