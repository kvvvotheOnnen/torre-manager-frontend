import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/periodo_gasto_comun.dart';
import '../repositories/gastos_comunes_repository.dart';

class GenerarBoletasGastoComunUseCase {
  const GenerarBoletasGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, PeriodoGastoComun>> execute(String periodo) {
    return _repository.generarPeriodo(periodo);
  }
}
