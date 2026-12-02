import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reserva.dart';
import '../repositories/reservas_repository.dart';

class CrearReservaUseCase {
  const CrearReservaUseCase(this._repository);

  final ReservasRepositoryInterface _repository;

  Future<Either<Failure, Reserva>> call({
    required String instalacionExtraId,
    required String unidadPrincipalId,
    required DateTime fecha,
    required int cantidadPersonas,
    required String motivo,
    required String nombreResponsable,
    required bool aceptaTerminos,
  }) {
    return _repository.crearReserva(
      instalacionExtraId: instalacionExtraId,
      unidadPrincipalId: unidadPrincipalId,
      fecha: fecha,
      cantidadPersonas: cantidadPersonas,
      motivo: motivo,
      nombreResponsable: nombreResponsable,
      aceptaTerminos: aceptaTerminos,
    );
  }
}
