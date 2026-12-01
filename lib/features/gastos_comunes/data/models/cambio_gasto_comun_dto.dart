import '../../domain/entities/cambio_gasto_comun.dart';

class CambioGastoComunDto {
  const CambioGastoComunDto({
    required this.id,
    required this.usuario,
    required this.tipo,
    required this.resumen,
    required this.creadoEn,
  });

  factory CambioGastoComunDto.fromJson(Map<String, dynamic> json) {
    return CambioGastoComunDto(
      id: '${json['id'] ?? ''}',
      usuario: json['usuario']?.toString(),
      tipo: '${json['tipo'] ?? ''}',
      resumen: '${json['resumen'] ?? ''}',
      creadoEn: _fecha(json['creado_en']),
    );
  }

  final String id;
  final String? usuario;
  final String tipo;
  final String resumen;
  final DateTime? creadoEn;

  CambioGastoComun toEntity() {
    return CambioGastoComun(
      id: id,
      usuario: usuario,
      tipo: tipo,
      resumen: resumen,
      creadoEn: creadoEn,
    );
  }
}

DateTime? _fecha(dynamic valor) {
  if (valor is! String || valor.isEmpty) return null;
  return DateTime.tryParse(valor);
}
