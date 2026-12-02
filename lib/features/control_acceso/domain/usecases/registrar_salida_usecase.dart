import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/acceso.dart';
import '../repositories/control_acceso_repository.dart';

class RegistrarSalidaUseCase {
  const RegistrarSalidaUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, Acceso>> call({
    required String id,
    required bool cerrarVehiculo,
  }) {
    return _repository.registrarSalida(
      id: id,
      cerrarVehiculo: cerrarVehiculo,
    );
  }
}
