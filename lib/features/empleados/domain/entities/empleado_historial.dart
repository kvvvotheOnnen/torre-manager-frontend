import 'package:equatable/equatable.dart';

enum TipoAccionEmpleado {
  creado,
  sueldoActualizado,
  eliminado,
  desconocida;

  static TipoAccionEmpleado desdeApi(String valor) {
    return switch (valor) {
      'creado' => TipoAccionEmpleado.creado,
      'sueldo_actualizado' => TipoAccionEmpleado.sueldoActualizado,
      'eliminado' => TipoAccionEmpleado.eliminado,
      _ => TipoAccionEmpleado.desconocida,
    };
  }

  String get etiqueta => switch (this) {
    TipoAccionEmpleado.creado => 'Trabajador ingresado',
    TipoAccionEmpleado.sueldoActualizado => 'Sueldo actualizado',
    TipoAccionEmpleado.eliminado => 'Trabajador eliminado',
    TipoAccionEmpleado.desconocida => 'Acción registrada',
  };
}

class EmpleadoHistorial extends Equatable {
  const EmpleadoHistorial({
    required this.id,
    required this.empleadoId,
    required this.empleadoNombre,
    required this.empleadoRut,
    required this.accion,
    required this.sueldoAnterior,
    required this.sueldoNuevo,
    required this.usuarioNombre,
    this.creadoEn,
  });

  final String id;
  final String? empleadoId;
  final String empleadoNombre;
  final String empleadoRut;
  final TipoAccionEmpleado accion;
  final int? sueldoAnterior;
  final int? sueldoNuevo;
  final String? usuarioNombre;
  final DateTime? creadoEn;

  @override
  List<Object?> get props => [
    id,
    empleadoId,
    empleadoNombre,
    empleadoRut,
    accion,
    sueldoAnterior,
    sueldoNuevo,
    usuarioNombre,
    creadoEn,
  ];
}
