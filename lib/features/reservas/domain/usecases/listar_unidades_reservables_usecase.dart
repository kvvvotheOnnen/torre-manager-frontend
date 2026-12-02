import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/espacio_reservable.dart';
import '../repositories/reservas_repository.dart';

class ListarUnidadesReservablesUseCase {
  const ListarUnidadesReservablesUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, List<UnidadReservable>>> call() {
    return _repository.listarUnidades();
  }
}
