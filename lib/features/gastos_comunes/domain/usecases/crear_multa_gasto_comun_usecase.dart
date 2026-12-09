import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/multa_unidad.dart';
import '../repositories/gastos_comunes_repository.dart';

class CrearMultaGastoComunUseCase {
  const CrearMultaGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, MultaUnidad>> execute({
    required String unidadPrincipalId,
    required int monto,
    required String motivo,
  }) {
    return _repository.crearMulta(
      unidadPrincipalId: unidadPrincipalId,
      monto: monto,
      motivo: motivo,
    );
  }
}
