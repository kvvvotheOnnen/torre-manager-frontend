import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/espacio_reservable.dart';
import '../repositories/reservas_repository.dart';

class ObtenerTerminosReservaUseCase {
  const ObtenerTerminosReservaUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, TerminosReserva>> call() {
    return _repository.obtenerTerminos();
  }
}
