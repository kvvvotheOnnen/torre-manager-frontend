import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_quincho.dart';
import '../repositories/historial_quincho_repository.dart';

class ListarHistorialQuinchoUseCase {
  const ListarHistorialQuinchoUseCase(this._repository);

  final HistorialQuinchoRepository _repository;

  Future<Either<Failure, List<HistorialQuinchoGuardado>>> execute({
    TipoHistorialQuincho? tipo,
  }) {
    return _repository.listar(tipo: tipo);
  }
}
