import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/conserjes/data/models/conserje_dto.dart';

void main() {
  test('parsea un conserje del backend', () {
    final dto = ConserjeDto.fromJson(const {
      'id': '7',
      'nombre': 'Conserje Demo',
      'email': 'conserje@example.test',
      'rut': '12345678-5',
      'estado': 'activo',
    });

    expect(dto.id, '7');
    expect(dto.nombre, 'Conserje Demo');
    expect(dto.correo, 'conserje@example.test');
    expect(dto.rut, '12345678-5');
    expect(dto.estado, 'activo');
    expect(dto.toEntity().estaActivo, isTrue);
  });

  test('tolera RUT y estado ausentes', () {
    final dto = ConserjeDto.fromJson(const {
      'id': 8,
      'nombre': 'Conserje Demo',
      'email': 'conserje@example.test',
    });

    expect(dto.rut, isNull);
    expect(dto.estado, '');
    expect(dto.toEntity().estaActivo, isFalse);
  });
}
