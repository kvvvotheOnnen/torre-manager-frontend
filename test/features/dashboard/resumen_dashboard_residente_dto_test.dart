import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/dashboard/data/models/resumen_dashboard_residente_dto.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/resumen_dashboard_residente.dart';

void main() {
  test('parsea deuda, próximo gasto, noticias y votaciones', () {
    final dto = ResumenDashboardResidenteDto.fromJson({
      'deudas_pendientes': {'total_pendiente': 45000, 'tiene_deuda': true},
      'proximo_gasto_comun': {
        'periodo': '2026-12',
        'periodo_nombre': 'Diciembre 2026',
        'fecha_generacion': '2026-12-05',
        'monto': 45000,
      },
      'noticias': [
        {
          'id': '10',
          'titulo': 'Corte de agua',
          'creado_en': '2026-12-06T10:00:00-03:00',
        },
      ],
      'votaciones': [
        {
          'id': '3',
          'titulo': 'Pintura de fachada',
          'fecha_fin': '2026-12-10',
          'estado_visual': 'por_caducar',
          'dias_restantes': 2,
        },
      ],
    });

    final resumen = dto.toEntity();

    expect(resumen.deudas?.totalPendiente, 45000);
    expect(resumen.deudas?.tieneDeuda, isTrue);
    expect(resumen.proximoGastoComun?.periodo, '2026-12');
    expect(resumen.proximoGastoComun?.fechaGeneracion, DateTime(2026, 12, 5));
    expect(resumen.noticias.single.titulo, 'Corte de agua');
    expect(
      resumen.votaciones.single.estadoVisual,
      EstadoVisualVotacion.porCaducar,
    );
    expect(resumen.votaciones.single.diasRestantes, 2);
  });

  test('tolera secciones nulas y listas vacías', () {
    final dto = ResumenDashboardResidenteDto.fromJson({
      'deudas_pendientes': null,
      'proximo_gasto_comun': null,
      'noticias': [],
      'votaciones': [],
    });

    final resumen = dto.toEntity();

    expect(resumen.deudas, isNull);
    expect(resumen.proximoGastoComun, isNull);
    expect(resumen.noticias, isEmpty);
    expect(resumen.votaciones, isEmpty);
    expect(resumen.tieneDatos, isFalse);
  });
}
