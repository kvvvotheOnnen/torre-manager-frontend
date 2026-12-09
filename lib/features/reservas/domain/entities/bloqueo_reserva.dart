import 'package:equatable/equatable.dart';

class BloqueoReserva extends Equatable {
  const BloqueoReserva({
    required this.id,
    required this.espacioId,
    required this.espacioNombre,
    required this.fecha,
    required this.motivo,
    required this.activo,
    required this.creadoPorNombre,
    required this.creadoEn,
    required this.desbloqueadoPorNombre,
    required this.desbloqueadoEn,
  });

  final String id;
  final String espacioId;
  final String espacioNombre;
  final DateTime fecha;
  final String motivo;
  final bool activo;
  final String? creadoPorNombre;
  final DateTime? creadoEn;
  final String? desbloqueadoPorNombre;
  final DateTime? desbloqueadoEn;

  @override
  List<Object?> get props => [
    id,
    espacioId,
    espacioNombre,
    fecha,
    motivo,
    activo,
    creadoPorNombre,
    creadoEn,
    desbloqueadoPorNombre,
    desbloqueadoEn,
  ];
}
