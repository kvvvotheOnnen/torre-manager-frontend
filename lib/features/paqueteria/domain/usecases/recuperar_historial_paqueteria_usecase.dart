import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_paqueteria.dart';
import '../repositories/historial_paqueteria_repository.dart';

/// Genera y guarda en el servidor el PDF de un día o mes ya terminado.
class RecuperarHistorialPaqueteriaUseCase {
  const RecuperarHistorialPaqueteriaUseCase(this._repository);

  final HistorialPaqueteriaRepository _repository;

  Future<Either<Failure, HistorialPaqueteriaGuardado>> execute(
    TipoHistorialPaqueteria tipo,
    String clave,
  ) {
    return _repository.recuperar(tipo, clave);
  }
}
