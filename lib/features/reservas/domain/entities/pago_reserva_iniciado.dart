import 'package:equatable/equatable.dart';

class PagoReservaIniciado extends Equatable {
  const PagoReservaIniciado({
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
