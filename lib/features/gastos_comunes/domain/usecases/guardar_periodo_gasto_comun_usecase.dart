import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/periodo_gasto_comun.dart';
import '../repositories/gastos_comunes_repository.dart';

class GuardarPeriodoGastoComunUseCase {
  const GuardarPeriodoGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, PeriodoGastoComun>> execute(
    String periodo, {
    required int totalGastosOrdinarios,
    required int totalGastosExtraordinarios,
  }) {
    return _repository.guardarPeriodo(
      periodo,
      totalGastosOrdinarios: totalGastosOrdinarios,
      totalGastosExtraordinarios: totalGastosExtraordinarios,
    );
  }
}
