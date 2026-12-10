import 'package:equatable/equatable.dart';

import 'resumen_alicuotas.dart';
import 'tarifa_clasificacion_gasto_comun.dart';

class ConfiguracionGastoComun extends Equatable {
  const ConfiguracionGastoComun({
    required this.proyectoId,
    required this.diaGeneracion,
    required this.tasaFondoReserva,
    required this.tasaInteresMora,
    required this.tarifaM3AguaCaliente,
    required this.configurada,
    required this.tarifas,
    required this.resumenAlicuotas,
    this.diaCorte = 27,
  });

  final String proyectoId;
  final int diaGeneracion;
  final double tasaFondoReserva;
  final double tasaInteresMora;
  final double tarifaM3AguaCaliente;
  final bool configurada;
  final List<TarifaClasificacionGastoComun> tarifas;
  final ResumenAlicuotas resumenAlicuotas;

  /// Día del mes en que cierra cada período de pagos (1 a 28).
  final int diaCorte;

  @override
  List<Object?> get props => [
    proyectoId,
    diaGeneracion,
    tasaFondoReserva,
    tasaInteresMora,
    tarifaM3AguaCaliente,
    configurada,
    tarifas,
    resumenAlicuotas,
    diaCorte,
  ];
}
