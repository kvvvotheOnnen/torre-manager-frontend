import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/historial_paqueteria_repository.dart';

/// PDF parcial con los movimientos de hoy; no se guarda en el servidor.
class VistaPreviaHistorialPaqueteriaUseCase {
  const VistaPreviaHistorialPaqueteriaUseCase(this._repository);

  final HistorialPaqueteriaRepository _repository;

  Future<Either<Failure, List<int>>> execute() => _repository.vistaPrevia();
}
