import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/reportes_repository.dart';

class ExportarPagosGastoComunUseCase {
  const ExportarPagosGastoComunUseCase(this._repository);

  final ReportesRepository _repository;

  /// [mes] identifica el período por su año y mes; el día se ignora.
  Future<Either<Failure, List<int>>> execute(DateTime mes) {
    return _repository.exportarPagosGastoComun(periodoDe(mes));
  }

  static String periodoDe(DateTime mes) =>
      '${mes.year}-${mes.month.toString().padLeft(2, '0')}';
}
