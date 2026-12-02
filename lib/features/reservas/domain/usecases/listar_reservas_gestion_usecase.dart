import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reserva.dart';
import '../repositories/reservas_repository.dart';

class ListarReservasGestionUseCase {
  const ListarReservasGestionUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, List<Reserva>>> call({String? estado}) {
    return _repository.listarReservas(estado: estado);
  }
}
