import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/bloqueo_reserva.dart';
import '../repositories/reservas_repository.dart';

class DesbloquearDiaReservaUseCase {
  const DesbloquearDiaReservaUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, BloqueoReserva>> call(String id) {
    return _repository.desbloquearDia(id);
  }
}
