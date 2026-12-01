import 'package:equatable/equatable.dart';

class BoletaGastoComun extends Equatable {
  const BoletaGastoComun({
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

  @override
  List<Object?> get props => [
    id,
    periodo,
    periodoNombre,
    unidadPrincipalId,
    unidadIdentificador,
    agrupacion,
    clasificacionId,
    clasificacion,
    alicuota,
    cobroOrdinario,
    cobroExtraordinario,
    cobroFondoReserva,
    cobroConsumo,
    montoUsoInstalaciones,
    montoMultas,
    saldoAnterior,
    interesMora,
    totalMes,
    totalAPagar,
    estado,
  ];
}
