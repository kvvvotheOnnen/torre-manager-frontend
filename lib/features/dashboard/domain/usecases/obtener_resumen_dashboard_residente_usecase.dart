import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/resumen_dashboard_residente.dart';
import '../repositories/metricas_dashboard_repository.dart';

class ObtenerResumenDashboardResidenteUseCase {
  const ObtenerResumenDashboardResidenteUseCase(this._repository);

  final MetricasDashboardRepository _repository;

  Future<Either<Failure, ResumenDashboardResidente>> call() {
    return _repository.obtenerResumenResidente();
  }
}
