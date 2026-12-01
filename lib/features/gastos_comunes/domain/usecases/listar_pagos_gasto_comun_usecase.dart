import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/pago_gasto_comun.dart';
import '../repositories/gastos_comunes_repository.dart';

class ListarPagosGastoComunUseCase {
  const ListarPagosGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, List<PagoGastoComun>>> execute({
    String? periodo,
    String? estado,
  }) {
    return _repository.listarPagosAdmin(periodo: periodo, estado: estado);
  }
}
