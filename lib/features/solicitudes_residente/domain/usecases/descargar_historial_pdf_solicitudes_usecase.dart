import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_pdf_solicitudes.dart';
import '../repositories/historial_pdf_solicitudes_repository.dart';

class DescargarHistorialPdfSolicitudesUseCase {
  const DescargarHistorialPdfSolicitudesUseCase(this._repository);

  final HistorialPdfSolicitudesRepository _repository;

  Future<Either<Failure, List<int>>> execute(
    HistorialPdfSolicitudesGuardado reporte,
  ) {
    return _repository.descargar(reporte.tipo, reporte.clave);
  }
}
