import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/cambio_unidad_historial.dart';
import '../repositories/cambio_unidad_residente_repository.dart';

class ListarHistorialCambioUnidadUseCase {
  const ListarHistorialCambioUnidadUseCase(this._repository);

  final CambioUnidadResidenteRepository _repository;

  Future<Either<Failure, List<CambioUnidadHistorial>>> call({String? tipo}) {
    return _repository.listarHistorial(tipo: tipo);
  }
}
