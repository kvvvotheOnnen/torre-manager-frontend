import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/unidad_multa.dart';
import '../repositories/gastos_comunes_repository.dart';

class ListarUnidadesMultaUseCase {
  const ListarUnidadesMultaUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, List<UnidadMulta>>> execute({String? busqueda}) {
    return _repository.listarUnidadesMulta(busqueda: busqueda);
  }
}
