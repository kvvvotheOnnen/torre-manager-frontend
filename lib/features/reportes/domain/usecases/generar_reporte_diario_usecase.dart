import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reporte_diario.dart';
import '../repositories/reportes_repository.dart';

class GenerarReporteDiarioUseCase {
  const GenerarReporteDiarioUseCase(this._repository);

  final ReportesRepository _repository;

  Future<Either<Failure, ReporteDiario>> execute(
    String fecha, {
    bool forzar = false,
  }) {
    return _repository.generar(fecha, forzar: forzar);
  }
}
