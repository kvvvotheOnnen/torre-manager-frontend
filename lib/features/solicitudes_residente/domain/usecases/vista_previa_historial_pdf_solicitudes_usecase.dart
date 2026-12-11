import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/historial_pdf_solicitudes_repository.dart';

/// PDF parcial con los movimientos de hoy; no se guarda en el servidor.
class VistaPreviaHistorialPdfSolicitudesUseCase {
  const VistaPreviaHistorialPdfSolicitudesUseCase(this._repository);

  final HistorialPdfSolicitudesRepository _repository;

  Future<Either<Failure, List<int>>> execute() => _repository.vistaPrevia();
}
