import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/empleados/data/models/empleado_dto.dart';
import 'package:torre_manager_frontend/features/empleados/data/models/empleado_historial_dto.dart';
import 'package:torre_manager_frontend/features/empleados/domain/entities/empleado_historial.dart';

void main() {
  test('EmpleadoDto parsea sueldo nulo y fechas', () {
    final dto = EmpleadoDto.fromJson(const {
      'id': 7,
      'nombre_completo': 'María Pérez',
      'ocupacion': 'Personal de limpieza',
      'rut': '12345678-5',
      'telefono': '+56 9 1234 5678',
      'telefono_emergencia': '+56 9 8765 4321',
      'sueldo_bruto': null,
      'creado_en': '2026-12-04T10:00:00-03:00',
      'actualizado_en': '2026-12-04T10:00:00-03:00',
    });

    final empleado = dto.toEntity();

    expect(empleado.id, '7');
    expect(empleado.nombreCompleto, 'María Pérez');
    expect(empleado.ocupacion, 'Personal de limpieza');
    expect(empleado.sueldoBruto, isNull);
    expect(empleado.tieneSueldo, isFalse);
    expect(empleado.creadoEn, isNotNull);
  });

  test('EmpleadoDto parsea sueldo numérico', () {
    final dto = EmpleadoDto.fromJson(const {
      'id': 7,
      'nombre_completo': 'María Pérez',
      'ocupacion': 'Personal de limpieza',
      'rut': '12345678-5',
      'telefono': '999999999',
      'telefono_emergencia': '888888888',
      'sueldo_bruto': 550000,
    });

    expect(dto.toEntity().sueldoBruto, 550000);
    expect(dto.toEntity().tieneSueldo, isTrue);
  });

  test('EmpleadoHistorialDto mapea acciones y sueldos', () {
    final dto = EmpleadoHistorialDto.fromJson(const {
      'id': 1,
      'empleado_id': 5,
      'empleado_nombre': 'María Pérez',
      'empleado_rut': '12345678-5',
      'accion': 'sueldo_actualizado',
      'sueldo_anterior': 500000,
      'sueldo_nuevo': 550000,
      'usuario_nombre': 'Admin',
      'creado_en': '2026-12-04T10:00:00-03:00',
    });

    final registro = dto.toEntity();

    expect(registro.accion, TipoAccionEmpleado.sueldoActualizado);
    expect(registro.sueldoAnterior, 500000);
    expect(registro.sueldoNuevo, 550000);
    expect(registro.usuarioNombre, 'Admin');
  });
}
