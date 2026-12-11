import '../../domain/entities/unidad_reporte.dart';

class UnidadReporteDto {
  const UnidadReporteDto({
    required this.id,
    required this.identificador,
    required this.etiqueta,
  });

  factory UnidadReporteDto.fromJson(Map<String, dynamic> json) {
    return UnidadReporteDto(
      id: '${json['id'] ?? ''}',
      identificador: '${json['identificador'] ?? ''}',
      etiqueta: '${json['etiqueta'] ?? ''}',
    );
  }

  final String id;
  final String identificador;
  final String etiqueta;

  UnidadReporte toEntity() => UnidadReporte(
    id: id,
    etiqueta: etiqueta.isNotEmpty ? etiqueta : identificador,
  );
}
