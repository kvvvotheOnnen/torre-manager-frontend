import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reserva.dart';
import '../repositories/reservas_repository.dart';

class CancelarReservaUseCase {
  const CancelarReservaUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, Reserva>> call(String id) {
    return _repository.cancelarReserva(id);
  }
}
