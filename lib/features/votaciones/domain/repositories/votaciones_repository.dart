import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/votacion.dart';

abstract interface class VotacionesRepositoryInterface {
  Future<Either<Failure, List<Votacion>>> listar({required String filtro});

  Future<Either<Failure, Votacion>> crear({
    required String titulo,
    required String descripcion,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required List<String> opciones,
  });

  Future<Either<Failure, Votacion>> votar({
    required String votacionId,
    required String opcionId,
  });
}
