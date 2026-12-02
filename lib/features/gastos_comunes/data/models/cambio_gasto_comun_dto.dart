import '../../domain/entities/cambio_gasto_comun.dart';
import 'cambio_campo_gasto_comun_dto.dart';

class CambioGastoComunDto {
  const CambioGastoComunDto({
    required this.id,
    required this.usuario,
    required this.tipo,
    required this.resumen,
    required this.creadoEn,
    this.cambios = const [],
  });

  factory CambioGastoComunDto.fromJson(Map<String, dynamic> json) {
    final cambios = (json['cambios'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (item) => CambioCampoGastoComunDto.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();

    return CambioGastoComunDto(
      id: '${json['id'] ?? ''}',
      usuario: json['usuario']?.toString(),
      tipo: '${json['tipo'] ?? ''}',
      resumen: '${json['resumen'] ?? ''}',
      creadoEn: _fecha(json['creado_en']),
      cambios: cambios,
    );
  }

  final String id;
  final String? usuario;
  final String tipo;
  final String resumen;
  final DateTime? creadoEn;
  final List<CambioCampoGastoComunDto> cambios;

  CambioGastoComun toEntity() {
    return CambioGastoComun(
      id: id,
      usuario: usuario,
      tipo: tipo,
      resumen: resumen,
      creadoEn: creadoEn,
      cambios: cambios.map((cambio) => cambio.toEntity()).toList(),
    );
  }
}

DateTime? _fecha(dynamic valor) {
  if (valor is! String || valor.isEmpty) return null;
  return DateTime.tryParse(valor);
}
