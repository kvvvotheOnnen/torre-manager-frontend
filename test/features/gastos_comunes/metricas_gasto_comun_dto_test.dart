import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/data/models/metricas_gasto_comun_dto.dart';

void main() {
  test('parsea métricas, períodos y serie de recaudación', () {
    final metricas = MetricasGastoComunDto.fromJson({
      'periodos': [
        {'periodo': '2026-12', 'nombre': 'diciembre 2026'},
      ],
      'periodo_seleccionado': '2026-12',
      'periodo_nombre': 'diciembre 2026',
      'metricas': {
        'total_unidades': 42,
        'unidades_pagadas': 21,
        'porcentaje_pagado': 50,
        'monto_recaudado': 1050000,
        'monto_emitido': 2100000,
        'monto_gastos_ordinarios': 2000000,
      },
      'recaudacion': [
        {
          'periodo': '2026-12',
          'nombre': 'diciembre 2026',
          'monto_recaudado': 1050000,
          'unidades_pagadas': 21,
          'total_unidades': 42,
        },
      ],
    }).toEntity();

    expect(metricas.periodoSeleccionado, '2026-12');
    expect(metricas.totalUnidades, 42);
    expect(metricas.unidadesPagadas, 21);
    expect(metricas.unidadesPendientes, 21);
    expect(metricas.porcentajePagado, 50);
    expect(metricas.montoRecaudado, 1050000);
    expect(metricas.montoGastosOrdinarios, 2000000);
    expect(metricas.porcentajeCoberturaGastos, 52.5);
    expect(metricas.balanceGastos, -950000);
    expect(metricas.periodos, hasLength(1));
    expect(metricas.recaudacion, hasLength(1));
    expect(metricas.recaudacion.first.montoRecaudado, 1050000);
  });

  test('tolera respuesta vacía', () {
    final metricas = MetricasGastoComunDto.fromJson({}).toEntity();

    expect(metricas.periodoSeleccionado, isNull);
    expect(metricas.totalUnidades, 0);
    expect(metricas.montoGastosOrdinarios, 0);
    expect(metricas.porcentajeCoberturaGastos, 0);
    expect(metricas.periodos, isEmpty);
    expect(metricas.recaudacion, isEmpty);
  });
}
