import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/espacio_reservable.dart';
import '../repositories/reservas_repository.dart';

class ObtenerCalendarioEspacioUseCase {
  const ObtenerCalendarioEspacioUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, CalendarioEspacio>> call({
    required String espacioId,
    required int anio,
    required int mes,
  }) {
    return _repository.obtenerCalendario(
      espacioId: espacioId,
      anio: anio,
      mes: mes,
    );
  }
}
