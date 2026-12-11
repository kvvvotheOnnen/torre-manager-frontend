import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_cambio_unidad.dart';
import '../repositories/historial_cambio_unidad_repository.dart';

/// Genera y guarda en el servidor el PDF de un día o mes ya terminado.
class RecuperarHistorialCambioUnidadUseCase {
  const RecuperarHistorialCambioUnidadUseCase(this._repository);

  final HistorialCambioUnidadRepository _repository;

  Future<Either<Failure, HistorialCambioUnidadGuardado>> execute(
    TipoHistorialCambioUnidad tipo,
    String clave,
  ) {
    return _repository.recuperar(tipo, clave);
  }
}
