import 'package:equatable/equatable.dart';

import 'periodo_metrica_gasto_comun.dart';
import 'punto_recaudacion_gasto_comun.dart';

class MetricasGastoComun extends Equatable {
  const MetricasGastoComun({
    required this.periodoSeleccionado,
    required this.periodoNombre,
    required this.totalUnidades,
    required this.unidadesPagadas,
    required this.porcentajePagado,
    required this.montoRecaudado,
    required this.montoEmitido,
    required this.montoGastosOrdinarios,
    required this.periodos,
    required this.recaudacion,
  });

  final String? periodoSeleccionado;
  final String? periodoNombre;
  final int totalUnidades;
  final int unidadesPagadas;
  final double porcentajePagado;
  final int montoRecaudado;
  final int montoEmitido;
  final int montoGastosOrdinarios;
  final List<PeriodoMetricaGastoComun> periodos;
  final List<PuntoRecaudacionGastoComun> recaudacion;

  int get unidadesPendientes => totalUnidades - unidadesPagadas;

  int get balanceGastos => montoRecaudado - montoGastosOrdinarios;

  double get porcentajeCoberturaGastos {
    if (montoGastosOrdinarios <= 0) return 0;
    return montoRecaudado / montoGastosOrdinarios * 100;
  }

  @override
  List<Object?> get props => [
    periodoSeleccionado,
    periodoNombre,
    totalUnidades,
    unidadesPagadas,
    porcentajePagado,
    montoRecaudado,
    montoEmitido,
    montoGastosOrdinarios,
    periodos,
    recaudacion,
  ];
}
