import 'package:equatable/equatable.dart';

class PeriodoGastoComun extends Equatable {
  const PeriodoGastoComun({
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

  bool get generado => estado == 'generado';

  @override
  List<Object?> get props => [
    id,
    periodo,
    periodoNombre,
    totalGastosOrdinarios,
    totalGastosExtraordinarios,
    tasaFondoReserva,
    tasaInteresMora,
    tarifaM3AguaCaliente,
    estado,
    generadoEn,
    generadoPor,
    boletasGeneradas,
    existe,
  ];
}
