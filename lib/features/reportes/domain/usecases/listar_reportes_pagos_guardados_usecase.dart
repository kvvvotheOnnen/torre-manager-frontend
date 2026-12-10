import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reporte_pagos_guardado.dart';
import '../repositories/reportes_repository.dart';

class ListarReportesPagosGuardadosUseCase {
  const ListarReportesPagosGuardadosUseCase(this._repository);

  final ReportesRepository _repository;

  Future<Either<Failure, List<ReportePagosGuardado>>> execute() {
    return _repository.listarPagosGuardados();
  }
}
