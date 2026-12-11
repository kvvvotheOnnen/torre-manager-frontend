import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/historial_quincho_repository.dart';

/// PDF parcial con los movimientos de hoy; no se guarda en el servidor.
class VistaPreviaHistorialQuinchoUseCase {
  const VistaPreviaHistorialQuinchoUseCase(this._repository);

  final HistorialQuinchoRepository _repository;

  Future<Either<Failure, List<int>>> execute() => _repository.vistaPrevia();
}
