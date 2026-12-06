import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/conserje.dart';
import '../repositories/conserjes_repository.dart';

class CrearConserjeUseCase {
  const CrearConserjeUseCase(this._repository);

  final ConserjesRepositoryInterface _repository;

  Future<Either<Failure, Conserje>> call({
    required String nombre,
    required String email,
    required String password,
    required String rut,
  }) {
    return _repository.crear(
      nombre: nombre,
      email: email,
      password: password,
      rut: rut,
    );
  }
}
