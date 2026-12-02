import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/configuracion_control_acceso.dart';
import '../repositories/control_acceso_repository.dart';

class ObtenerConfiguracionUseCase {
  const ObtenerConfiguracionUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, ConfiguracionControlAcceso>> call() {
    return _repository.obtenerConfiguracion();
  }
}
