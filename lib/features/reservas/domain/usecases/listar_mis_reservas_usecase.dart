import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reserva.dart';
import '../repositories/reservas_repository.dart';

class ListarMisReservasUseCase {
  const ListarMisReservasUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, List<Reserva>>> call() {
    return _repository.listarMisReservas();
  }
}
