import '../../domain/entities/empleado.dart';

class EmpleadoDto {
  const EmpleadoDto({
    required this.id,
    required this.nombreCompleto,
    required this.ocupacion,
    required this.rut,
    required this.telefono,
    required this.telefonoEmergencia,
    required this.sueldoBruto,
    required this.creadoEn,
    required this.actualizadoEn,
  });

  factory EmpleadoDto.fromJson(Map<String, dynamic> json) {
    return EmpleadoDto(
      id: '${json['id'] ?? ''}',
      nombreCompleto: '${json['nombre_completo'] ?? ''}',
      ocupacion: '${json['ocupacion'] ?? ''}',
      rut: '${json['rut'] ?? ''}',
      telefono: '${json['telefono'] ?? ''}',
      telefonoEmergencia: '${json['telefono_emergencia'] ?? ''}',
      sueldoBruto: _entero(json['sueldo_bruto']),
      creadoEn: _fecha(json['creado_en']),
      actualizadoEn: _fecha(json['actualizado_en']),
    );
  }

  final String id;
  final String nombreCompleto;
  final String ocupacion;
  final String rut;
  final String telefono;
  final String telefonoEmergencia;
  final int? sueldoBruto;
  final DateTime? creadoEn;
  final DateTime? actualizadoEn;

  Empleado toEntity() {
    return Empleado(
      id: id,
      nombreCompleto: nombreCompleto,
      ocupacion: ocupacion,
      rut: rut,
      telefono: telefono,
      telefonoEmergencia: telefonoEmergencia,
      sueldoBruto: sueldoBruto,
      creadoEn: creadoEn,
      actualizadoEn: actualizadoEn,
    );
  }

  static int? _entero(dynamic valor) {
    if (valor == null) return null;
    if (valor is int) return valor;
    if (valor is num) return valor.toInt();
    return int.tryParse('$valor');
  }

  static DateTime? _fecha(dynamic valor) {
    if (valor == null) return null;
    return DateTime.tryParse('$valor')?.toLocal();
  }
}
