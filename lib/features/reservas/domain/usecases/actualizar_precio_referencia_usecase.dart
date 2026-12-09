import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/espacio_reservable.dart';
import '../repositories/reservas_repository.dart';

class ActualizarPrecioReferenciaUseCase {
  const ActualizarPrecioReferenciaUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, EspacioReservable>> call({
    required String espacioId,
    required int precioReferencia,
  }) {
    return _repository.actualizarPrecioReferencia(
      espacioId: espacioId,
      precioReferencia: precioReferencia,
    );
  }
}
