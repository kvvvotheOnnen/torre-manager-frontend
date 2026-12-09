import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reserva.dart';
import '../repositories/reservas_repository.dart';

class AprobarReservaUseCase {
  const AprobarReservaUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, Reserva>> call(String id, {required int monto}) {
    return _repository.aprobarReserva(id, monto: monto);
  }
}
