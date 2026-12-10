import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reporte_diario.dart';

abstract interface class ReportesRepository {
  Future<Either<Failure, List<ReporteDiario>>> listar({String? fecha});

  Future<Either<Failure, ReporteDiario>> generar(
    String fecha, {
    bool forzar = false,
  });

  Future<Either<Failure, List<int>>> descargar(String fecha);

  Future<Either<Failure, List<int>>> previsualizar(String fecha);

  /// PDF de los pagos de gasto común del período `AAAA-MM`.
  Future<Either<Failure, List<int>>> exportarPagosGastoComun(String periodo);
}
