import '../../domain/entities/empleado_historial.dart';

class EmpleadoHistorialDto {
  const EmpleadoHistorialDto({
    required this.id,
    required this.empleadoId,
    required this.empleadoNombre,
    required this.empleadoRut,
    required this.accion,
    required this.sueldoAnterior,
    required this.sueldoNuevo,
    required this.usuarioNombre,
    required this.creadoEn,
  });

  factory EmpleadoHistorialDto.fromJson(Map<String, dynamic> json) {
    return EmpleadoHistorialDto(
      id: '${json['id'] ?? ''}',
      empleadoId: _texto(json['empleado_id']),
      empleadoNombre: '${json['empleado_nombre'] ?? ''}',
      empleadoRut: '${json['empleado_rut'] ?? ''}',
      accion: TipoAccionEmpleado.desdeApi('${json['accion'] ?? ''}'),
      sueldoAnterior: _entero(json['sueldo_anterior']),
      sueldoNuevo: _entero(json['sueldo_nuevo']),
      usuarioNombre: _texto(json['usuario_nombre']),
      creadoEn: _fecha(json['creado_en']),
    );
  }

  final String id;
  final String? empleadoId;
  final String empleadoNombre;
  final String empleadoRut;
  final TipoAccionEmpleado accion;
  final int? sueldoAnterior;
  final int? sueldoNuevo;
  final String? usuarioNombre;
  final DateTime? creadoEn;

  EmpleadoHistorial toEntity() {
    return EmpleadoHistorial(
      id: id,
      empleadoId: empleadoId,
      empleadoNombre: empleadoNombre,
      empleadoRut: empleadoRut,
      accion: accion,
      sueldoAnterior: sueldoAnterior,
      sueldoNuevo: sueldoNuevo,
      usuarioNombre: usuarioNombre,
      creadoEn: creadoEn,
    );
  }

  static String? _texto(dynamic valor) {
    if (valor == null) return null;
    final texto = '$valor'.trim();
    return texto.isEmpty || texto == 'null' ? null : texto;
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
