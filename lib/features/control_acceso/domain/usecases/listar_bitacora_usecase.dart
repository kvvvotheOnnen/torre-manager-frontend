import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/acceso.dart';
import '../repositories/control_acceso_repository.dart';

class ListarBitacoraUseCase {
  const ListarBitacoraUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, List<Acceso>>> call({
    String? fecha,
    String? tipoPersona,
    bool? soloAbiertos,
  }) {
    return _repository.listarBitacora(
      fecha: fecha,
      tipoPersona: tipoPersona,
      soloAbiertos: soloAbiertos,
    );
  }
}
