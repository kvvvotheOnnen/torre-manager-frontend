import 'package:equatable/equatable.dart';

class PagoIniciadoGastoComun extends Equatable {
  const PagoIniciadoGastoComun({
    required this.pagoId,
    required this.redirectUrl,
    required this.monto,
  });

  final String pagoId;
  final String redirectUrl;
  final int monto;

  @override
  List<Object?> get props => [pagoId, redirectUrl, monto];
}
