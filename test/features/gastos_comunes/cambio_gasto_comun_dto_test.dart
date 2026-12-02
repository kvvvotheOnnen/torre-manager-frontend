import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/data/models/cambio_gasto_comun_dto.dart';

void main() {
  test('parsea el antes y después de cada campo', () {
    final dto = CambioGastoComunDto.fromJson({
      'id': 1,
      'usuario': 'Admin Demo',
      'tipo': 'configuracion',
      'resumen': 'Actualizó la configuración.',
      'creado_en': '2026-12-01T18:40:00Z',
      'cambios': [
        {
          'campo': 'dia_generacion',
          'etiqueta': 'Día de generación',
          'antes': 5,
          'despues': 10,
          'formato': 'entero',
        },
        {
          'campo': 'alicuota:estandar',
          'etiqueta': 'Alícuota Estándar',
          'antes': null,
          'despues': 2.3166,
          'formato': 'porcentaje',
        },
      ],
    }).toEntity();

    expect(dto.usuario, 'Admin Demo');
    expect(dto.cambios, hasLength(2));
    expect(dto.cambios[0].etiqueta, 'Día de generación');
    expect(dto.cambios[0].antes, 5);
    expect(dto.cambios[0].despues, 10);
    expect(dto.cambios[1].antes, isNull);
    expect(dto.cambios[1].despues, 2.3166);
  });

  test('tolera historiales antiguos sin detalle de cambios', () {
    final dto = CambioGastoComunDto.fromJson({
      'id': 1,
      'tipo': 'periodo',
      'resumen': 'Actualizó los totales.',
      'creado_en': '2026-12-01T18:40:00Z',
    }).toEntity();

    expect(dto.cambios, isEmpty);
  });
}
