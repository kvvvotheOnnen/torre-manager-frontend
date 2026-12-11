import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_pdf_solicitudes.dart';
import '../repositories/historial_pdf_solicitudes_repository.dart';

class ListarHistorialPdfSolicitudesUseCase {
  const ListarHistorialPdfSolicitudesUseCase(this._repository);

  final HistorialPdfSolicitudesRepository _repository;

  Future<Either<Failure, List<HistorialPdfSolicitudesGuardado>>> execute({
    TipoHistorialPdfSolicitudes? tipo,
  }) {
    return _repository.listar(tipo: tipo);
  }
}
