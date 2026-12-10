import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/reportes_repository.dart';

class PrevisualizarReporteDiarioUseCase {
  const PrevisualizarReporteDiarioUseCase(this._repository);

  final ReportesRepository _repository;

  Future<Either<Failure, List<int>>> execute(String fecha) {
    return _repository.previsualizar(fecha);
  }
}
