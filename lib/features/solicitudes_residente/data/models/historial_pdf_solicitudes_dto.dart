import '../../domain/entities/historial_pdf_solicitudes.dart';

class HistorialPdfSolicitudesDto {
  const HistorialPdfSolicitudesDto({
    required this.tipo,
    required this.clave,
    required this.tamano,
    required this.generadoEn,
  });

  factory HistorialPdfSolicitudesDto.fromJson(Map<String, dynamic> json) {
    final generadoEn = json['generado_en'];
    final tamano = json['tamano'];

    return HistorialPdfSolicitudesDto(
      tipo: '${json['tipo'] ?? ''}',
      clave: '${json['clave'] ?? ''}',
      tamano: tamano is int ? tamano : int.tryParse('${tamano ?? ''}'),
      generadoEn: generadoEn is String && generadoEn.isNotEmpty
          ? DateTime.tryParse(generadoEn)
          : null,
    );
  }

  final String tipo;
  final String clave;
  final int? tamano;
  final DateTime? generadoEn;

  HistorialPdfSolicitudesGuardado toEntity() {
    return HistorialPdfSolicitudesGuardado(
      tipo: tipo == 'mensual'
          ? TipoHistorialPdfSolicitudes.mensual
          : TipoHistorialPdfSolicitudes.diario,
      clave: clave,
      tamano: tamano,
      generadoEn: generadoEn,
    );
  }
}
