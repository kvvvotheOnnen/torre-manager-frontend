import '../../domain/entities/reporte_diario.dart';

class ReporteDiarioDto {
  const ReporteDiarioDto({
    required this.id,
    required this.proyectoId,
    required this.fecha,
    required this.estado,
    required this.tamano,
    required this.generadoEn,
    required this.error,
  });

  factory ReporteDiarioDto.fromJson(Map<String, dynamic> json) {
    final generadoEn = json['generado_en'];

    return ReporteDiarioDto(
      id: '${json['id'] ?? ''}',
      proyectoId: '${json['proyecto_id'] ?? ''}',
      fecha: '${json['fecha'] ?? ''}',
      estado: '${json['estado'] ?? 'pendiente'}',
      tamano: json['tamano'] == null ? null : _entero(json['tamano']),
      generadoEn: generadoEn is String && generadoEn.isNotEmpty
          ? DateTime.tryParse(generadoEn)
          : null,
      error: json['error']?.toString(),
    );
  }

  final String id;
  final String proyectoId;
  final String fecha;
  final String estado;
  final int? tamano;
  final DateTime? generadoEn;
  final String? error;

  ReporteDiario toEntity() {
    return ReporteDiario(
      id: id,
      proyectoId: proyectoId,
      fecha: fecha,
      estado: estado,
      tamano: tamano,
      generadoEn: generadoEn,
      error: error,
    );
  }
}

int _entero(dynamic valor) {
  if (valor is int) return valor;
  return int.tryParse('$valor') ?? 0;
}
