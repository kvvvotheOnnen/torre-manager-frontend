import '../../domain/entities/resumen_alicuotas.dart';

class ResumenAlicuotasDto {
  const ResumenAlicuotasDto({required this.total, required this.valido});

  factory ResumenAlicuotasDto.fromJson(Map<String, dynamic> json) {
    return ResumenAlicuotasDto(
      total: _decimal(json['total']),
      valido: json['valido'] == true,
    );
  }

  final double total;
  final bool valido;

  ResumenAlicuotas toEntity() {
    return ResumenAlicuotas(total: total, valido: valido);
  }
}

double _decimal(dynamic valor) {
  if (valor is num) return valor.toDouble();
  return double.tryParse('$valor') ?? 0;
}
