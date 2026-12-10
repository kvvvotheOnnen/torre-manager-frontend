import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/data/models/configuracion_gasto_comun_dto.dart';

void main() {
  test('lee el día de corte del período', () {
    final dto = ConfiguracionGastoComunDto.fromJson(const {
      'proyecto_id': 6,
      'dia_generacion': 1,
      'dia_corte': 25,
    });

    expect(dto.toEntity().diaCorte, 25);
  });

  test('usa el día 27 si la API no envía día de corte', () {
    final dto = ConfiguracionGastoComunDto.fromJson(const {
      'proyecto_id': 6,
      'dia_generacion': 1,
    });

    expect(dto.toEntity().diaCorte, 27);
  });
}
