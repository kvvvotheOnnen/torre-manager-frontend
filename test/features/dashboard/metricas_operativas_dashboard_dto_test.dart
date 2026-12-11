import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/dashboard/data/models/metricas_operativas_dashboard_dto.dart';

void main() {
  test('parsea métricas operativas completas', () {
    final dto = MetricasOperativasDashboardDto.fromJson({
      'gastos_comunes': {
        'periodo': '2026-12',
        'periodo_nombre': 'Diciembre 2026',
        'total_unidades': 10,
        'unidades_pagadas': 7,
        'porcentaje_pagado': 70.0,
        'monto_recaudado': 7000,
        'monto_emitido': 10000,
        'monto_gastos_ordinarios': 8000,
        'recaudacion': [
          {
            'periodo': '2026-12',
            'nombre': 'Diciembre 2026',
            'monto_recaudado': 7000,
            'unidades_pagadas': 7,
            'total_unidades': 10,
          },
        ],
      },
      'votaciones': {
        'activas': 2,
        'programadas': 1,
        'cerradas': 3,
        'total_votos': 12,
      },
      'unidades': {'total': 10, 'con_residentes': 8, 'sin_residentes': 2},
      'reservas_pendientes': 4,
      'paquetes_pendientes': 5,
      'publicaciones_pendientes': 6,
      'publicaciones_disponibles': 7,
      'solicitudes_residentes_pendientes': 8,
      'control_acceso': {'visitas_esperadas_hoy': 9, 'accesos_abiertos': 10},
      'recaudacion_reservas': {
        'periodo': '2026-12',
        'periodo_nombre': 'Diciembre 2026',
        'monto_recaudado': 30000,
        'pagos': 1,
      },
    });

    final metricas = dto.toEntity();

    expect(metricas.gastosComunes?.totalUnidades, 10);
    expect(metricas.gastosComunes?.porcentajePagado, 70.0);
    expect(metricas.gastosComunes?.recaudacion.single.periodo, '2026-12');
    expect(metricas.gastosComunes?.recaudacion.single.montoRecaudado, 7000);
    expect(metricas.votaciones?.totalVotos, 12);
    expect(metricas.unidades?.sinResidentes, 2);
    expect(metricas.reservasPendientes, 4);
    expect(metricas.paquetesPendientes, 5);
    expect(metricas.publicacionesPendientes, 6);
    expect(metricas.publicacionesDisponibles, 7);
    expect(metricas.solicitudesResidentesPendientes, 8);
    expect(metricas.controlAcceso?.visitasEsperadasHoy, 9);
    expect(metricas.controlAcceso?.accesosAbiertos, 10);
    expect(metricas.recaudacionReservas?.periodo, '2026-12');
    expect(metricas.recaudacionReservas?.periodoNombre, 'Diciembre 2026');
    expect(metricas.recaudacionReservas?.montoRecaudado, 30000);
    expect(metricas.recaudacionReservas?.pagos, 1);
    expect(metricas.tieneDatos, isTrue);
  });

  test('tolera secciones nulas o ausentes', () {
    final dto = MetricasOperativasDashboardDto.fromJson({
      'gastos_comunes': null,
      'votaciones': null,
      'unidades': null,
      'reservas_pendientes': null,
      'paquetes_pendientes': null,
      'publicaciones_pendientes': null,
    });

    final metricas = dto.toEntity();

    expect(metricas.gastosComunes, isNull);
    expect(metricas.votaciones, isNull);
    expect(metricas.unidades, isNull);
    expect(metricas.recaudacionReservas, isNull);
    expect(metricas.tieneDatos, isFalse);
  });

  test('solo la recaudación de instalaciones cuenta como datos', () {
    final metricas = MetricasOperativasDashboardDto.fromJson({
      'recaudacion_reservas': {
        'periodo': '2026-12',
        'periodo_nombre': 'Diciembre 2026',
        'monto_recaudado': '0',
        'pagos': 0,
      },
    }).toEntity();

    expect(metricas.recaudacionReservas?.montoRecaudado, 0);
    expect(metricas.tieneDatos, isTrue);
  });
}
