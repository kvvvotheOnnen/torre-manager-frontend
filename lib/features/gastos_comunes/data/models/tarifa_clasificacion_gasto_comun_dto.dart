import '../../domain/entities/tarifa_clasificacion_gasto_comun.dart';

class TarifaClasificacionGastoComunDto {
  const TarifaClasificacionGastoComunDto({
    required this.clasificacionId,
    required this.nombre,
    required this.unidades,
    required this.alicuota,
  });

  factory TarifaClasificacionGastoComunDto.fromJson(Map<String, dynamic> json) {
    return TarifaClasificacionGastoComunDto(
      clasificacionId: json['clasificacion_id']?.toString(),
      nombre: '${json['nombre'] ?? ''}',
      unidades: _entero(json['unidades']),
      alicuota: _decimal(json['alicuota']),
    );
  }

  final String? clasificacionId;
  final String nombre;
  final int unidades;
  final double alicuota;

  TarifaClasificacionGastoComun toEntity() {
    return TarifaClasificacionGastoComun(
      clasificacionId: clasificacionId,
      nombre: nombre,
      unidades: unidades,
      alicuota: alicuota,
    );
  }
}

int _entero(dynamic valor) {
  if (valor is int) return valor;
  return int.tryParse('$valor') ?? 0;
}

double _decimal(dynamic valor) {
  if (valor is num) return valor.toDouble();
  return double.tryParse('$valor') ?? 0;
}
