import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/boleta_gasto_comun.dart';
import '../entities/cambio_gasto_comun.dart';
import '../entities/configuracion_gasto_comun.dart';
import '../entities/estado_cuenta_gasto_comun.dart';
import '../entities/metricas_gasto_comun.dart';
import '../entities/pago_gasto_comun.dart';
import '../entities/pago_iniciado_gasto_comun.dart';
import '../entities/periodo_gasto_comun.dart';

abstract interface class GastosComunesRepository {
  Future<Either<Failure, ConfiguracionGastoComun>> obtenerConfiguracion();

  Future<Either<Failure, ConfiguracionGastoComun>> guardarConfiguracion({
    required int diaGeneracion,
    required double tasaFondoReserva,
    required double tasaInteresMora,
    required double tarifaM3AguaCaliente,
    required List<({String? clasificacionId, double alicuota})> tarifas,
  });

  Future<Either<Failure, PeriodoGastoComun>> obtenerPeriodo(String periodo);

  Future<Either<Failure, PeriodoGastoComun>> guardarPeriodo(
    String periodo, {
    required int totalGastosOrdinarios,
    required int totalGastosExtraordinarios,
  });

  Future<Either<Failure, PeriodoGastoComun>> generarPeriodo(String periodo);

  Future<Either<Failure, List<CambioGastoComun>>> listarHistorial();

  Future<Either<Failure, List<BoletaGastoComun>>> listarBoletas();

  Future<Either<Failure, MetricasGastoComun>> obtenerMetricas({
    String? periodo,
  });

  Future<Either<Failure, EstadoCuentaGastoComun>> obtenerEstadoCuenta();

  Future<Either<Failure, PagoIniciadoGastoComun>> iniciarPago(String boletaId);

  Future<Either<Failure, List<PagoGastoComun>>> listarPagosAdmin({
    String? periodo,
    String? estado,
  });
}
