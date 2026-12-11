import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_quincho.dart';
import '../repositories/historial_quincho_repository.dart';

class DescargarHistorialQuinchoUseCase {
  const DescargarHistorialQuinchoUseCase(this._repository);

  final HistorialQuinchoRepository _repository;

  Future<Either<Failure, List<int>>> execute(HistorialQuinchoGuardado reporte) {
    return _repository.descargar(reporte.tipo, reporte.clave);
  }
}
