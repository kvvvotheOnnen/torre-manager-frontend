import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_pdf_solicitudes.dart';

abstract interface class HistorialPdfSolicitudesRepository {
  Future<Either<Failure, List<HistorialPdfSolicitudesGuardado>>> listar({
    TipoHistorialPdfSolicitudes? tipo,
  });

  Future<Either<Failure, HistorialPdfSolicitudesGuardado>> recuperar(
    TipoHistorialPdfSolicitudes tipo,
    String clave,
  );

  Future<Either<Failure, List<int>>> descargar(
    TipoHistorialPdfSolicitudes tipo,
    String clave,
  );

  Future<Either<Failure, List<int>>> vistaPrevia();
}
