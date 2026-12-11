import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_quincho.dart';
import '../repositories/historial_quincho_repository.dart';

/// Genera y guarda en el servidor el PDF de un día o mes ya terminado.
class RecuperarHistorialQuinchoUseCase {
  const RecuperarHistorialQuinchoUseCase(this._repository);

  final HistorialQuinchoRepository _repository;

  Future<Either<Failure, HistorialQuinchoGuardado>> execute(
    TipoHistorialQuincho tipo,
    String clave,
  ) {
    return _repository.recuperar(tipo, clave);
  }
}
