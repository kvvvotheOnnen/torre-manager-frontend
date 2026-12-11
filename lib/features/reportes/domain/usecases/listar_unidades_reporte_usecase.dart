import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/unidad_reporte.dart';
import '../repositories/reportes_repository.dart';

class ListarUnidadesReporteUseCase {
  const ListarUnidadesReporteUseCase(this._repository);

  final ReportesRepository _repository;

  Future<Either<Failure, List<UnidadReporte>>> execute() {
    return _repository.listarUnidadesGastoComun();
  }
}
