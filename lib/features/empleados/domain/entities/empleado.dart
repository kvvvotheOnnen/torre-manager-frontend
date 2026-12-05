import 'package:equatable/equatable.dart';

class Empleado extends Equatable {
  const Empleado({
    required this.id,
    required this.nombreCompleto,
    required this.ocupacion,
    required this.rut,
    required this.telefono,
    required this.telefonoEmergencia,
    required this.sueldoBruto,
    this.creadoEn,
    this.actualizadoEn,
  });

  final String id;
  final String nombreCompleto;
  final String ocupacion;
  final String rut;
  final String telefono;
  final String telefonoEmergencia;
  final int? sueldoBruto;
  final DateTime? creadoEn;
  final DateTime? actualizadoEn;

  bool get tieneSueldo => sueldoBruto != null && sueldoBruto! > 0;

  @override
  List<Object?> get props => [
    id,
    nombreCompleto,
    ocupacion,
    rut,
    telefono,
    telefonoEmergencia,
    sueldoBruto,
    creadoEn,
    actualizadoEn,
  ];
}
