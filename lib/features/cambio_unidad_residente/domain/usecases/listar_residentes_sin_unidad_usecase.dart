import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/residente_sin_unidad.dart';
import '../repositories/cambio_unidad_residente_repository.dart';

class ListarResidentesSinUnidadUseCase {
  const ListarResidentesSinUnidadUseCase(this._repository);

  final CambioUnidadResidenteRepository _repository;

  Future<Either<Failure, List<ResidenteSinUnidad>>> call({
    required String email,
  }) {
    return _repository.listarResidentesSinUnidad(email: email);
  }
}
