import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/metricas_gasto_comun.dart';
import '../repositories/gastos_comunes_repository.dart';

class ObtenerMetricasGastoComunUseCase {
  const ObtenerMetricasGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, MetricasGastoComun>> execute({String? periodo}) {
    return _repository.obtenerMetricas(periodo: periodo);
  }
}
