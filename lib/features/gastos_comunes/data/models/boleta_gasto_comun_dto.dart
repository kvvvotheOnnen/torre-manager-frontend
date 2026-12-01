import '../../domain/entities/boleta_gasto_comun.dart';

class BoletaGastoComunDto {
  const BoletaGastoComunDto({
    required this.id,
    required this.periodo,
    required this.periodoNombre,
    required this.unidadPrincipalId,
    required this.unidadIdentificador,
    required this.agrupacion,
    required this.clasificacionId,
    required this.clasificacion,
    required this.alicuota,
    required this.cobroOrdinario,
    required this.cobroExtraordinario,
    required this.cobroFondoReserva,
    required this.cobroConsumo,
    required this.montoUsoInstalaciones,
    required this.montoMultas,
    required this.saldoAnterior,
    required this.interesMora,
    required this.totalMes,
    required this.totalAPagar,
    required this.estado,
  });

  factory BoletaGastoComunDto.fromJson(Map<String, dynamic> json) {
    return BoletaGastoComunDto(
      id: '${json['id'] ?? ''}',
      periodo: '${json['periodo'] ?? ''}',
      periodoNombre: '${json['periodo_nombre'] ?? ''}',
      unidadPrincipalId: '${json['unidad_principal_id'] ?? ''}',
      unidadIdentificador: '${json['unidad_identificador'] ?? ''}',
      agrupacion: json['agrupacion']?.toString(),
      clasificacionId: json['clasificacion_id']?.toString(),
      clasificacion: '${json['clasificacion'] ?? 'Estándar'}',
      alicuota: _decimal(json['alicuota']),
      cobroOrdinario: _entero(json['cobro_ordinario']),
      cobroExtraordinario: _entero(json['cobro_extraordinario']),
      cobroFondoReserva: _entero(json['cobro_fondo_reserva']),
      cobroConsumo: _entero(json['cobro_consumo']),
      montoUsoInstalaciones: _entero(json['monto_uso_instalaciones']),
      montoMultas: _entero(json['monto_multas']),
      saldoAnterior: _entero(json['saldo_anterior']),
      interesMora: _entero(json['interes_mora']),
      totalMes: _entero(json['total_mes']),
      totalAPagar: _entero(json['total_a_pagar']),
      estado: '${json['estado'] ?? 'pendiente'}',
    );
  }

  final String id;
  final String periodo;
  final String periodoNombre;
  final String unidadPrincipalId;
  final String unidadIdentificador;
  final String? agrupacion;
  final String? clasificacionId;
  final String clasificacion;
  final double alicuota;
  final int cobroOrdinario;
  final int cobroExtraordinario;
  final int cobroFondoReserva;
  final int cobroConsumo;
  final int montoUsoInstalaciones;
  final int montoMultas;
  final int saldoAnterior;
  final int interesMora;
  final int totalMes;
  final int totalAPagar;
  final String estado;

  BoletaGastoComun toEntity() {
    return BoletaGastoComun(
      id: id,
      periodo: periodo,
      periodoNombre: periodoNombre,
      unidadPrincipalId: unidadPrincipalId,
      unidadIdentificador: unidadIdentificador,
      agrupacion: agrupacion,
      clasificacionId: clasificacionId,
      clasificacion: clasificacion,
      alicuota: alicuota,
      cobroOrdinario: cobroOrdinario,
      cobroExtraordinario: cobroExtraordinario,
      cobroFondoReserva: cobroFondoReserva,
      cobroConsumo: cobroConsumo,
      montoUsoInstalaciones: montoUsoInstalaciones,
      montoMultas: montoMultas,
      saldoAnterior: saldoAnterior,
      interesMora: interesMora,
      totalMes: totalMes,
      totalAPagar: totalAPagar,
      estado: estado,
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
