import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reserva.dart';
import '../repositories/reservas_repository.dart';

class RechazarReservaUseCase {
  const RechazarReservaUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, Reserva>> call({
    required String id,
    required String motivo,
  }) {
    return _repository.rechazarReserva(id: id, motivo: motivo);
  }
}
