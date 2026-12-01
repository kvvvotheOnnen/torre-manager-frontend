import 'package:equatable/equatable.dart';

import 'boleta_gasto_comun.dart';
import 'multa_gasto_comun.dart';
import 'pago_gasto_comun.dart';

class EstadoCuentaGastoComun extends Equatable {
  const EstadoCuentaGastoComun({
    required this.boletas,
    required this.pagos,
    required this.multasTotal,
    required this.multasDetalle,
    required this.atrasos,
    required this.atrasosTotal,
    required this.totalPendiente,
    required this.totalPagado,
  });

  final List<BoletaGastoComun> boletas;
  final List<PagoGastoComun> pagos;
  final int multasTotal;
  final List<MultaGastoComun> multasDetalle;
  final List<BoletaGastoComun> atrasos;
  final int atrasosTotal;
  final int totalPendiente;
  final int totalPagado;

  bool get tieneMultas => multasTotal > 0;
  bool get tieneAtrasos => atrasosTotal > 0;

  @override
  List<Object?> get props => [
    boletas,
    pagos,
    multasTotal,
    multasDetalle,
    atrasos,
    atrasosTotal,
    totalPendiente,
    totalPagado,
  ];
}
