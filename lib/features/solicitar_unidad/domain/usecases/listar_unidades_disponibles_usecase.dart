import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../registro_residente/domain/entities/registro_residente.dart';
import '../repositories/solicitar_unidad_repository.dart';

class ListarUnidadesDisponiblesUseCase {
  const ListarUnidadesDisponiblesUseCase(this._repository);

  final SolicitarUnidadRepository _repository;

  Future<Either<Failure, List<UnidadRegistro>>> call(
    String proyectoId,
    TipoVinculoRegistro tipo,
  ) => _repository.listarUnidadesDisponibles(proyectoId, tipo);
}
