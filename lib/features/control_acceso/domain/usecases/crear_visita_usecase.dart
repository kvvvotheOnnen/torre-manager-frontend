import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/visita.dart';
import '../repositories/control_acceso_repository.dart';

class CrearVisitaUseCase {
  const CrearVisitaUseCase(this._repository);

  final ControlAccesoRepositoryInterface _repository;

  Future<Either<Failure, Visita>> call({
    required String unidadPrincipalId,
    required String nombreVisitante,
    String? documento,
    String? telefono,
    required int cantidadPersonas,
    required DateTime fecha,
    required String horaDesde,
    required String horaHasta,
    required bool requiereEstacionamiento,
    String? patente,
    String? notas,
  }) {
    return _repository.crearVisita(
      unidadPrincipalId: unidadPrincipalId,
      nombreVisitante: nombreVisitante,
      documento: documento,
      telefono: telefono,
      cantidadPersonas: cantidadPersonas,
      fecha: fecha,
      horaDesde: horaDesde,
      horaHasta: horaHasta,
      requiereEstacionamiento: requiereEstacionamiento,
      patente: patente,
      notas: notas,
    );
  }
}
