import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/votacion.dart';
import '../repositories/votaciones_repository.dart';

class CrearVotacionUseCase {
  const CrearVotacionUseCase(this._repository);

  final VotacionesRepositoryInterface _repository;

  Future<Either<Failure, Votacion>> execute({
    required String titulo,
    required String descripcion,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required List<String> opciones,
  }) {
    return _repository.crear(
      titulo: titulo,
      descripcion: descripcion,
      fechaInicio: fechaInicio,
      fechaFin: fechaFin,
      opciones: opciones,
    );
  }
}
