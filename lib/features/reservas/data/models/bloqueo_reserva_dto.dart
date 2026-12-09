import '../../domain/entities/bloqueo_reserva.dart';
import 'reservas_dto_utils.dart';

class BloqueoReservaDto {
  const BloqueoReservaDto({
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

  factory BloqueoReservaDto.fromJson(Map<String, dynamic> json) {
    return BloqueoReservaDto(
      id: textoRequerido(json['id']),
      espacioId: textoRequerido(json['instalacion_extra_id']),
      espacioNombre: textoRequerido(json['espacio_nombre']),
      fecha: fechaRequerida(json['fecha']),
      motivo: textoRequerido(json['motivo']),
      activo: booleano(json['activo']),
      creadoPorNombre: textoOpcional(json['creado_por_nombre']),
      creadoEn: fechaOpcional(json['creado_en']),
      desbloqueadoPorNombre: textoOpcional(json['desbloqueado_por_nombre']),
      desbloqueadoEn: fechaOpcional(json['desbloqueado_en']),
    );
  }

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

  BloqueoReserva toEntity() {
    return BloqueoReserva(
      id: id,
      espacioId: espacioId,
      espacioNombre: espacioNombre,
      fecha: fecha,
      motivo: motivo,
      activo: activo,
      creadoPorNombre: creadoPorNombre,
      creadoEn: creadoEn,
      desbloqueadoPorNombre: desbloqueadoPorNombre,
      desbloqueadoEn: desbloqueadoEn,
    );
  }
}
