import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/pago_iniciado_gasto_comun.dart';
import '../repositories/gastos_comunes_repository.dart';

class IniciarPagoGastoComunUseCase {
  const IniciarPagoGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, PagoIniciadoGastoComun>> execute(
    String boletaId, {
    bool incluirMultas = false,
  }) {
    return _repository.iniciarPago(boletaId, incluirMultas: incluirMultas);
  }
}
