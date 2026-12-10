import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/reportes/data/models/reporte_pagos_guardado_dto.dart';
import 'package:torre_manager_frontend/features/reportes/domain/entities/reporte_pagos_guardado.dart';
import 'package:torre_manager_frontend/features/reportes/presentation/widgets/pagos_gasto_comun_reporte_view.dart';

void main() {
  test('convierte un reporte mensual guardado', () {
    final reporte = ReportePagosGuardadoDto.fromJson(const {
      'tipo': 'mensual',
      'clave': '2027-01',
      'tamano': 2048,
      'generado_en': '2027-01-27T03:20:00+00:00',
    }).toEntity();

    expect(reporte.tipo, TipoReportePagos.mensual);
    expect(reporte.tamano, 2048);
    expect(reporte.generadoEn, isNotNull);
    expect(etiquetaReportePagos(reporte), 'Enero 2027');
  });

  test('convierte un reporte diario sin metadatos', () {
    final reporte = ReportePagosGuardadoDto.fromJson(const {
      'tipo': 'diario',
      'clave': '2027-01-26',
    }).toEntity();

    expect(reporte.tipo, TipoReportePagos.diario);
    expect(reporte.tamano, isNull);
    expect(etiquetaReportePagos(reporte), '26/01/2027');
  });
}
