import '../../domain/entities/periodo_gasto_comun.dart';

class PeriodoGastoComunDto {
  const PeriodoGastoComunDto({
    required this.id,
    required this.periodo,
    required this.periodoNombre,
    required this.totalGastosOrdinarios,
    required this.totalGastosExtraordinarios,
    required this.tasaFondoReserva,
    required this.tasaInteresMora,
    required this.tarifaM3AguaCaliente,
    required this.estado,
    required this.generadoEn,
    required this.generadoPor,
    required this.boletasGeneradas,
    required this.existe,
  });

  factory PeriodoGastoComunDto.fromJson(Map<String, dynamic> json) {
    return PeriodoGastoComunDto(
      id: json['id']?.toString(),
      periodo: '${json['periodo'] ?? ''}',
      periodoNombre: '${json['periodo_nombre'] ?? ''}',
      totalGastosOrdinarios: _entero(json['total_gastos_ordinarios']),
      totalGastosExtraordinarios: _entero(json['total_gastos_extraordinarios']),
      tasaFondoReserva: _decimal(json['tasa_fondo_reserva']),
      tasaInteresMora: _decimal(json['tasa_interes_mora']),
      tarifaM3AguaCaliente: _decimal(json['tarifa_m3_agua_caliente']),
      estado: '${json['estado'] ?? 'borrador'}',
      generadoEn: _fecha(json['generado_en']),
      generadoPor: json['generado_por']?.toString(),
      boletasGeneradas: _entero(json['boletas_generadas']),
      existe: json['existe'] == true,
    );
  }

  final String? id;
  final String periodo;
  final String periodoNombre;
  final int totalGastosOrdinarios;
  final int totalGastosExtraordinarios;
  final double tasaFondoReserva;
  final double tasaInteresMora;
  final double tarifaM3AguaCaliente;
  final String estado;
  final DateTime? generadoEn;
  final String? generadoPor;
  final int boletasGeneradas;
  final bool existe;

  PeriodoGastoComun toEntity() {
    return PeriodoGastoComun(
      id: id,
      periodo: periodo,
      periodoNombre: periodoNombre,
      totalGastosOrdinarios: totalGastosOrdinarios,
      totalGastosExtraordinarios: totalGastosExtraordinarios,
      tasaFondoReserva: tasaFondoReserva,
      tasaInteresMora: tasaInteresMora,
      tarifaM3AguaCaliente: tarifaM3AguaCaliente,
      estado: estado,
      generadoEn: generadoEn,
      generadoPor: generadoPor,
      boletasGeneradas: boletasGeneradas,
      existe: existe,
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

DateTime? _fecha(dynamic valor) {
  if (valor is! String || valor.isEmpty) return null;
  return DateTime.tryParse(valor);
}
