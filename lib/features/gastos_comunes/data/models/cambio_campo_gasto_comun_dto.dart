import '../../domain/entities/cambio_campo_gasto_comun.dart';

class CambioCampoGastoComunDto {
  const CambioCampoGastoComunDto({
    required this.campo,
    required this.etiqueta,
    required this.antes,
    required this.despues,
    required this.formato,
  });

  factory CambioCampoGastoComunDto.fromJson(Map<String, dynamic> json) {
    return CambioCampoGastoComunDto(
      campo: '${json['campo'] ?? ''}',
      etiqueta: '${json['etiqueta'] ?? ''}',
      antes: json['antes'],
      despues: json['despues'],
      formato: '${json['formato'] ?? 'texto'}',
    );
  }

  final String campo;
  final String etiqueta;
  final Object? antes;
  final Object? despues;
  final String formato;

  CambioCampoGastoComun toEntity() {
    return CambioCampoGastoComun(
      campo: campo,
      etiqueta: etiqueta,
      antes: antes,
      despues: despues,
      formato: formato,
    );
  }
}
