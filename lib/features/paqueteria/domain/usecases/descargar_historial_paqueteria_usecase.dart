import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_paqueteria.dart';
import '../repositories/historial_paqueteria_repository.dart';

class DescargarHistorialPaqueteriaUseCase {
  const DescargarHistorialPaqueteriaUseCase(this._repository);

  final HistorialPaqueteriaRepository _repository;

  Future<Either<Failure, List<int>>> execute(
    HistorialPaqueteriaGuardado reporte,
  ) {
    return _repository.descargar(reporte.tipo, reporte.clave);
  }
}
