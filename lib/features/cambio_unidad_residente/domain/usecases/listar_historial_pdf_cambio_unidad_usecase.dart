import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_cambio_unidad.dart';
import '../repositories/historial_cambio_unidad_repository.dart';

class ListarHistorialPdfCambioUnidadUseCase {
  const ListarHistorialPdfCambioUnidadUseCase(this._repository);

  final HistorialCambioUnidadRepository _repository;

  Future<Either<Failure, List<HistorialCambioUnidadGuardado>>> execute({
    TipoHistorialCambioUnidad? tipo,
  }) {
    return _repository.listar(tipo: tipo);
  }
}
