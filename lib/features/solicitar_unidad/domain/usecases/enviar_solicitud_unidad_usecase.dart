import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/solicitud_unidad.dart';
import '../repositories/solicitar_unidad_repository.dart';

class EnviarSolicitudUnidadUseCase {
  const EnviarSolicitudUnidadUseCase(this._repository);

  final SolicitarUnidadRepository _repository;

  Future<Either<Failure, String>> call(SolicitudUnidad solicitud) =>
      _repository.solicitar(solicitud);
}
