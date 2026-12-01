import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/estado_cuenta_gasto_comun.dart';
import '../repositories/gastos_comunes_repository.dart';

class ObtenerEstadoCuentaGastoComunUseCase {
  const ObtenerEstadoCuentaGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, EstadoCuentaGastoComun>> execute() {
    return _repository.obtenerEstadoCuenta();
  }
}
