import '../../domain/entities/pago_gasto_comun.dart';

class PagoGastoComunDto {
  const PagoGastoComunDto({
    required this.id,
    required this.boletaId,
    required this.periodo,
    required this.periodoNombre,
    required this.unidadPrincipalId,
    required this.unidadIdentificador,
    required this.agrupacion,
    required this.usuario,
    required this.monto,
    required this.estado,
    required this.responseCode,
    required this.estadoTransbank,
    required this.authorizationCode,
    required this.paymentTypeCode,
    required this.installmentsNumber,
    required this.cardLast4,
    required this.transaccionEn,
    required this.pagadoEn,
    required this.creadoEn,
    this.incluyeMultas = false,
    this.montoMultas = 0,
  });

  factory PagoGastoComunDto.fromJson(Map<String, dynamic> json) {
    return PagoGastoComunDto(
      id: '${json['id'] ?? ''}',
      boletaId: '${json['boleta_id'] ?? ''}',
      periodo: '${json['periodo'] ?? ''}',
      periodoNombre: '${json['periodo_nombre'] ?? ''}',
      unidadPrincipalId: '${json['unidad_principal_id'] ?? ''}',
      unidadIdentificador: '${json['unidad_identificador'] ?? ''}',
      agrupacion: json['agrupacion']?.toString(),
      usuario: json['usuario']?.toString(),
      monto: _entero(json['monto']),
      estado: '${json['estado'] ?? 'iniciado'}',
      responseCode: json['response_code'] == null
          ? null
          : _entero(json['response_code']),
      estadoTransbank: json['estado_transbank']?.toString(),
      authorizationCode: json['authorization_code']?.toString(),
      paymentTypeCode: json['payment_type_code']?.toString(),
      installmentsNumber: json['installments_number'] == null
          ? null
          : _entero(json['installments_number']),
      cardLast4: json['card_last4']?.toString(),
      transaccionEn: _fecha(json['transaccion_en']),
      pagadoEn: _fecha(json['pagado_en']),
      creadoEn: _fecha(json['creado_en']),
      incluyeMultas: json['incluye_multas'] as bool? ?? false,
      montoMultas: _entero(json['monto_multas']),
    );
  }

  final String id;
  final String boletaId;
  final String periodo;
  final String periodoNombre;
  final String unidadPrincipalId;
  final String unidadIdentificador;
  final String? agrupacion;
  final String? usuario;
  final int monto;
  final String estado;
  final int? responseCode;
  final String? estadoTransbank;
  final String? authorizationCode;
  final String? paymentTypeCode;
  final int? installmentsNumber;
  final String? cardLast4;
  final DateTime? transaccionEn;
  final DateTime? pagadoEn;
  final DateTime? creadoEn;
  final bool incluyeMultas;
  final int montoMultas;

  PagoGastoComun toEntity() {
    return PagoGastoComun(
      id: id,
      boletaId: boletaId,
      periodo: periodo,
      periodoNombre: periodoNombre,
      unidadPrincipalId: unidadPrincipalId,
      unidadIdentificador: unidadIdentificador,
      agrupacion: agrupacion,
      usuario: usuario,
      monto: monto,
      estado: estado,
      responseCode: responseCode,
      estadoTransbank: estadoTransbank,
      authorizationCode: authorizationCode,
      paymentTypeCode: paymentTypeCode,
      installmentsNumber: installmentsNumber,
      cardLast4: cardLast4,
      transaccionEn: transaccionEn,
      pagadoEn: pagadoEn,
      creadoEn: creadoEn,
      incluyeMultas: incluyeMultas,
      montoMultas: montoMultas,
    );
  }
}

int _entero(dynamic valor) {
  if (valor is int) return valor;
  return int.tryParse('$valor') ?? 0;
}

DateTime? _fecha(dynamic valor) {
  if (valor is! String || valor.isEmpty) return null;
  return DateTime.tryParse(valor);
}
