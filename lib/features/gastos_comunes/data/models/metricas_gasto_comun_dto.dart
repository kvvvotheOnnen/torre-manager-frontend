import '../../domain/entities/metricas_gasto_comun.dart';
import '../../domain/entities/periodo_metrica_gasto_comun.dart';
import '../../domain/entities/punto_recaudacion_gasto_comun.dart';

class MetricasGastoComunDto {
  const MetricasGastoComunDto({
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

  factory MetricasGastoComunDto.fromJson(Map<String, dynamic> json) {
    final metricas = json['metricas'];
    final metricasMap = metricas is Map
        ? Map<String, dynamic>.from(metricas)
        : const <String, dynamic>{};

    final periodos = (json['periodos'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (item) => PeriodoMetricaGastoComun(
            periodo: '${item['periodo'] ?? ''}',
            nombre: '${item['nombre'] ?? ''}',
          ),
        )
        .toList();

    final recaudacion = (json['recaudacion'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (item) => PuntoRecaudacionGastoComun(
            periodo: '${item['periodo'] ?? ''}',
            nombre: '${item['nombre'] ?? ''}',
            montoRecaudado: _entero(item['monto_recaudado']),
            unidadesPagadas: _entero(item['unidades_pagadas']),
            totalUnidades: _entero(item['total_unidades']),
          ),
        )
        .toList();

    return MetricasGastoComunDto(
      periodoSeleccionado: json['periodo_seleccionado']?.toString(),
      periodoNombre: json['periodo_nombre']?.toString(),
      totalUnidades: _entero(metricasMap['total_unidades']),
      unidadesPagadas: _entero(metricasMap['unidades_pagadas']),
      porcentajePagado: _decimal(metricasMap['porcentaje_pagado']),
      montoRecaudado: _entero(metricasMap['monto_recaudado']),
      montoEmitido: _entero(metricasMap['monto_emitido']),
      montoGastosOrdinarios: _entero(metricasMap['monto_gastos_ordinarios']),
      periodos: periodos,
      recaudacion: recaudacion,
    );
  }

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

  MetricasGastoComun toEntity() {
    return MetricasGastoComun(
      periodoSeleccionado: periodoSeleccionado,
      periodoNombre: periodoNombre,
      totalUnidades: totalUnidades,
      unidadesPagadas: unidadesPagadas,
      porcentajePagado: porcentajePagado,
      montoRecaudado: montoRecaudado,
      montoEmitido: montoEmitido,
      montoGastosOrdinarios: montoGastosOrdinarios,
      periodos: periodos,
      recaudacion: recaudacion,
    );
  }
}

int _entero(dynamic valor) {
  if (valor is int) return valor;
  return int.tryParse('$valor') ?? 0;
}

double _decimal(dynamic valor) {
  if (valor is num) return valor.toDouble();
  return double.tryParse('$valor') ?? 0;
}
