import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/configuracion_control_acceso.dart';
import '../repositories/control_acceso_repository.dart';

class ActualizarConfiguracionUseCase {
  const ActualizarConfiguracionUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, ConfiguracionControlAcceso>> call({
    required String horaLimite,
    required int minutosTolerancia,
  }) {
    return _repository.actualizarConfiguracion(
      horaLimite: horaLimite,
      minutosTolerancia: minutosTolerancia,
    );
  }
}
