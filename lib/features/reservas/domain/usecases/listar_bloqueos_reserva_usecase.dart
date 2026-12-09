import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/bloqueo_reserva.dart';
import '../repositories/reservas_repository.dart';

class ListarBloqueosReservaUseCase {
  const ListarBloqueosReservaUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, List<BloqueoReserva>>> call({
    String? espacioId,
    bool? activo,
  }) {
    return _repository.listarBloqueos(espacioId: espacioId, activo: activo);
  }
}
