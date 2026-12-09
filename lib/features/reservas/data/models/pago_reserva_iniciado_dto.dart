import '../../domain/entities/pago_reserva_iniciado.dart';
import 'reservas_dto_utils.dart';

class PagoReservaIniciadoDto {
  const PagoReservaIniciadoDto({
    required this.pagoId,
    required this.redirectUrl,
    required this.monto,
  });

  factory PagoReservaIniciadoDto.fromJson(Map<String, dynamic> json) {
    return PagoReservaIniciadoDto(
      pagoId: textoRequerido(json['pago_id']),
      redirectUrl: textoRequerido(json['redirect_url']),
      monto: entero(json['monto']),
    );
  }

  final String pagoId;
  final String redirectUrl;
  final int monto;

  PagoReservaIniciado toEntity() {
    return PagoReservaIniciado(
      pagoId: pagoId,
      redirectUrl: redirectUrl,
      monto: monto,
    );
  }
}
