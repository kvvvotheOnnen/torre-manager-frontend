import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/configuracion_gasto_comun.dart';
import '../repositories/gastos_comunes_repository.dart';

class ObtenerConfiguracionGastoComunUseCase {
  const ObtenerConfiguracionGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, ConfiguracionGastoComun>> execute() {
    return _repository.obtenerConfiguracion();
  }
}
