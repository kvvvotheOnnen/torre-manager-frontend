import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/bloqueo_reserva.dart';
import '../repositories/reservas_repository.dart';

class BloquearDiaReservaUseCase {
  const BloquearDiaReservaUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, BloqueoReserva>> call({
    required String espacioId,
    required DateTime fecha,
    required String motivo,
  }) {
    return _repository.bloquearDia(
      espacioId: espacioId,
      fecha: fecha,
      motivo: motivo,
    );
  }
}
