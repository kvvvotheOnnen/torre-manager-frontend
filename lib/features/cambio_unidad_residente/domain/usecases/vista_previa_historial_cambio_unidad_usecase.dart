import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/historial_cambio_unidad_repository.dart';

/// PDF parcial con los movimientos de hoy; no se guarda en el servidor.
class VistaPreviaHistorialCambioUnidadUseCase {
  const VistaPreviaHistorialCambioUnidadUseCase(this._repository);

  final HistorialCambioUnidadRepository _repository;

  Future<Either<Failure, List<int>>> execute() => _repository.vistaPrevia();
}
