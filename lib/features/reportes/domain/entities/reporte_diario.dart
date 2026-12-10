import 'package:equatable/equatable.dart';

class ReporteDiario extends Equatable {
  const ReporteDiario({
    required this.id,
    required this.proyectoId,
    required this.fecha,
    required this.estado,
    this.tamano,
    this.generadoEn,
    this.error,
  });

  final String id;
  final String proyectoId;
  final String fecha;
  final String estado;
  final int? tamano;
  final DateTime? generadoEn;
  final String? error;

  bool get generado => estado == 'generado';
  bool get fallido => estado == 'fallido';

  @override
  List<Object?> get props => [
    id,
    proyectoId,
    fecha,
    estado,
    tamano,
    generadoEn,
    error,
  ];
}
