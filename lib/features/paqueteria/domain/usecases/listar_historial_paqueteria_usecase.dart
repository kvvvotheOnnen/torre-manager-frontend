import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_paqueteria.dart';
import '../repositories/historial_paqueteria_repository.dart';

class ListarHistorialPaqueteriaUseCase {
  const ListarHistorialPaqueteriaUseCase(this._repository);

  final HistorialPaqueteriaRepository _repository;

  Future<Either<Failure, List<HistorialPaqueteriaGuardado>>> execute({
    TipoHistorialPaqueteria? tipo,
  }) {
    return _repository.listar(tipo: tipo);
  }
}
