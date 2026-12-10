import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/configuracion_gasto_comun.dart';
import '../repositories/gastos_comunes_repository.dart';

class GuardarConfiguracionGastoComunUseCase {
  const GuardarConfiguracionGastoComunUseCase(this._repository);

  final GastosComunesRepository _repository;

  Future<Either<Failure, ConfiguracionGastoComun>> execute({
    required int diaGeneracion,
    int diaCorte = 27,
    required double tasaFondoReserva,
    required double tasaInteresMora,
    required double tarifaM3AguaCaliente,
    required List<({String? clasificacionId, double alicuota})> tarifas,
  }) {
    return _repository.guardarConfiguracion(
      diaGeneracion: diaGeneracion,
      diaCorte: diaCorte,
      tasaFondoReserva: tasaFondoReserva,
      tasaInteresMora: tasaInteresMora,
      tarifaM3AguaCaliente: tarifaM3AguaCaliente,
      tarifas: tarifas,
    );
  }
}
