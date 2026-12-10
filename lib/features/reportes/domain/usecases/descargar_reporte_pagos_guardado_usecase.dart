import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reporte_pagos_guardado.dart';
import '../repositories/reportes_repository.dart';

class DescargarReportePagosGuardadoUseCase {
  const DescargarReportePagosGuardadoUseCase(this._repository);

  final ReportesRepository _repository;

  Future<Either<Failure, List<int>>> execute(ReportePagosGuardado reporte) {
    return _repository.descargarPagoGuardado(reporte.tipo.name, reporte.clave);
  }
}
