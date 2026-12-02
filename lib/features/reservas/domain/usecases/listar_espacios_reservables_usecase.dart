import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/espacio_reservable.dart';
import '../repositories/reservas_repository.dart';

class ListarEspaciosReservablesUseCase {
  const ListarEspaciosReservablesUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, List<EspacioReservable>>> call() {
    return _repository.listarEspacios();
  }
}
