import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_pdf_solicitudes.dart';
import '../repositories/historial_pdf_solicitudes_repository.dart';

/// Genera y guarda en el servidor el PDF de un día o mes ya terminado.
class RecuperarHistorialPdfSolicitudesUseCase {
  const RecuperarHistorialPdfSolicitudesUseCase(this._repository);

  final HistorialPdfSolicitudesRepository _repository;

  Future<Either<Failure, HistorialPdfSolicitudesGuardado>> execute(
    TipoHistorialPdfSolicitudes tipo,
    String clave,
  ) {
    return _repository.recuperar(tipo, clave);
  }
}
