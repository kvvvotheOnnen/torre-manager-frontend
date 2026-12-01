import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/cambio_gasto_comun.dart';
import '../repositories/gastos_comunes_repository.dart';

class ListarHistorialGastoComunUseCase {
  const ListarHistorialGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, List<CambioGastoComun>>> execute() {
    return _repository.listarHistorial();
  }
}
