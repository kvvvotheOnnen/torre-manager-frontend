import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/metricas_operativas_dashboard.dart';
import '../repositories/metricas_dashboard_repository.dart';

class ObtenerMetricasDashboardUseCase {
  const ObtenerMetricasDashboardUseCase(this._repository);

  final MetricasDashboardRepository _repository;

  Future<Either<Failure, MetricasOperativasDashboard>> call() {
    return _repository.obtenerOperativas();
  }
}
