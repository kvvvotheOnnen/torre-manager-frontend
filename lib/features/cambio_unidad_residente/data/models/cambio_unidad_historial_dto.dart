import '../../domain/entities/cambio_unidad_historial.dart';

class CambioUnidadHistorialDto {
  const CambioUnidadHistorialDto({
    required this.id,
    required this.tipo,
    required this.resumen,
    required this.datos,
    this.usuario,
    this.creadoEn,
  });

  factory CambioUnidadHistorialDto.fromJson(Map<String, dynamic> json) {
    return CambioUnidadHistorialDto(
      id: '${json['id'] ?? ''}',
      usuario: json['usuario']?.toString(),
      tipo: '${json['tipo'] ?? ''}',
      resumen: '${json['resumen'] ?? ''}',
      creadoEn: _fecha(json['creado_en']),
      datos: json['datos'] is Map
          ? Map<String, dynamic>.from(json['datos'] as Map)
          : const {},
    );
  }

  final String id;
  final String? usuario;
  final String tipo;
  final String resumen;
  final DateTime? creadoEn;
  final Map<String, dynamic> datos;

  CambioUnidadHistorial toEntity() {
    return CambioUnidadHistorial(
      id: id,
      usuario: usuario,
      tipo: tipo,
      resumen: resumen,
      creadoEn: creadoEn,
      datos: datos,
    );
  }
}

DateTime? _fecha(dynamic valor) {
  if (valor is! String || valor.isEmpty) return null;
  return DateTime.tryParse(valor);
}
