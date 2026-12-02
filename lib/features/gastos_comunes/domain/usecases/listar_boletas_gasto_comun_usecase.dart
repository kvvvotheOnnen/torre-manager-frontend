import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/boleta_gasto_comun.dart';
import '../repositories/gastos_comunes_repository.dart';

class ListarBoletasGastoComunUseCase {
  const ListarBoletasGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, List<BoletaGastoComun>>> execute() {
    return _repository.listarBoletas();
  }
}
