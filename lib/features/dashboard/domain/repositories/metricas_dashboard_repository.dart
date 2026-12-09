import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/metricas_operativas_dashboard.dart';
import '../entities/resumen_dashboard_residente.dart';

abstract interface class MetricasDashboardRepository {
  Future<Either<Failure, MetricasOperativasDashboard>> obtenerOperativas();

  Future<Either<Failure, ResumenDashboardResidente>> obtenerResumenResidente();
}
