import '../../domain/entities/unidad_multa.dart';

class UnidadMultaDto {
  const UnidadMultaDto({
    required this.id,
    required this.identificador,
    required this.agrupacion,
    required this.etiqueta,
  });

  factory UnidadMultaDto.fromJson(Map<String, dynamic> json) {
    return UnidadMultaDto(
      id: '${json['id'] ?? ''}',
      identificador: '${json['identificador'] ?? ''}',
      agrupacion: json['agrupacion']?.toString(),
      etiqueta: '${json['etiqueta'] ?? ''}',
    );
  }

  final String id;
  final String identificador;
  final String? agrupacion;
  final String etiqueta;

  UnidadMulta toEntity() {
    return UnidadMulta(
      id: id,
      identificador: identificador,
      agrupacion: agrupacion,
    );
  }
}
