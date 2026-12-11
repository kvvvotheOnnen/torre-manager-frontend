import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reporte_diario.dart';
import '../entities/reporte_pagos_guardado.dart';
import '../entities/unidad_reporte.dart';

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

  /// PDF de pagos guardados automáticamente, del más reciente al más antiguo.
  Future<Either<Failure, List<ReportePagosGuardado>>> listarPagosGuardados();

  Future<Either<Failure, List<int>>> descargarPagoGuardado(
    String tipo,
    String clave,
  );

  /// Unidades del proyecto activo para los reportes por unidad.
  Future<Either<Failure, List<UnidadReporte>>> listarUnidadesGastoComun();

  /// PDF (vista previa, no se guarda) del historial de gasto común de una
  /// unidad entre dos meses `AAAA-MM`.
  Future<Either<Failure, List<int>>> historialGastoComunUnidad(
    String unidadId, {
    required String desde,
    required String hasta,
  });
}
