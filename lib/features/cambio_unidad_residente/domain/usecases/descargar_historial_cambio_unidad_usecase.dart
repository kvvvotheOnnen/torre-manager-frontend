import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_cambio_unidad.dart';
import '../repositories/historial_cambio_unidad_repository.dart';

class DescargarHistorialCambioUnidadUseCase {
  const DescargarHistorialCambioUnidadUseCase(this._repository);

  final HistorialCambioUnidadRepository _repository;

  Future<Either<Failure, List<int>>> execute(
    HistorialCambioUnidadGuardado reporte,
  ) {
    return _repository.descargar(reporte.tipo, reporte.clave);
  }
}
