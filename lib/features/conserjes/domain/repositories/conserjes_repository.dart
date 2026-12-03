import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/conserje.dart';

abstract interface class ConserjesRepositoryInterface {
  Future<Either<Failure, List<Conserje>>> listar();

  Future<Either<Failure, Conserje>> crear({
    required String nombre,
    required String email,
    required String password,
    required String rut,
  });

  Future<Either<Failure, Conserje>> vincular(String email);

  Future<Either<Failure, Conserje>> cambiarEstado({
    required String id,
    required String estado,
  });
}
