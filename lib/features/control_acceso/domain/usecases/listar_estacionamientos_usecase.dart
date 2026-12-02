import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/estacionamiento.dart';
import '../repositories/control_acceso_repository.dart';

class ListarEstacionamientosUseCase {
  const ListarEstacionamientosUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, List<Estacionamiento>>> call() {
    return _repository.listarEstacionamientos();
  }
}
