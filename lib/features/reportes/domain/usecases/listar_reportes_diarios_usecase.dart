import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reporte_diario.dart';
import '../repositories/reportes_repository.dart';

class ListarReportesDiariosUseCase {
  const ListarReportesDiariosUseCase(this._repository);

  final ReportesRepository _repository;

  Future<Either<Failure, List<ReporteDiario>>> execute({String? fecha}) {
    return _repository.listar(fecha: fecha);
  }
}
