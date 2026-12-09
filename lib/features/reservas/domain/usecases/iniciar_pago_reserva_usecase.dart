import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/pago_reserva_iniciado.dart';
import '../repositories/reservas_repository.dart';

class IniciarPagoReservaUseCase {
  const IniciarPagoReservaUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, PagoReservaIniciado>> call(String reservaId) {
    return _repository.iniciarPagoReserva(reservaId);
  }
}
