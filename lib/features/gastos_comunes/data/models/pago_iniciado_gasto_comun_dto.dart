import '../../domain/entities/pago_iniciado_gasto_comun.dart';

class PagoIniciadoGastoComunDto {
  const PagoIniciadoGastoComunDto({
    required this.pagoId,
    required this.redirectUrl,
    required this.monto,
  });

  factory PagoIniciadoGastoComunDto.fromJson(Map<String, dynamic> json) {
    return PagoIniciadoGastoComunDto(
      pagoId: '${json['pago_id'] ?? ''}',
      redirectUrl: '${json['redirect_url'] ?? ''}',
      monto: _entero(json['monto']),
    );
  }

  final String pagoId;
  final String redirectUrl;
  final int monto;

  PagoIniciadoGastoComun toEntity() {
    return PagoIniciadoGastoComun(
      pagoId: pagoId,
      redirectUrl: redirectUrl,
      monto: monto,
    );
  }
}

int _entero(dynamic valor) {
  if (valor is int) return valor;
  return int.tryParse('$valor') ?? 0;
}
