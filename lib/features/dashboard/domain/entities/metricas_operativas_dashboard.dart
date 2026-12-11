import 'package:equatable/equatable.dart';

class MetricasRecaudacionDashboard extends Equatable {
  const MetricasRecaudacionDashboard({
    required this.periodo,
    required this.nombre,
    required this.montoRecaudado,
    required this.unidadesPagadas,
    required this.totalUnidades,
  });

  final String periodo;
  final String nombre;
  final int montoRecaudado;
  final int unidadesPagadas;
  final int totalUnidades;

  @override
  List<Object?> get props => [
    periodo,
    nombre,
    montoRecaudado,
    unidadesPagadas,
    totalUnidades,
  ];
}

class MetricasGastosComunesDashboard extends Equatable {
  const MetricasGastosComunesDashboard({
    required this.periodo,
    required this.periodoNombre,
    required this.totalUnidades,
    required this.unidadesPagadas,
    required this.porcentajePagado,
    required this.montoRecaudado,
    required this.montoEmitido,
    required this.montoGastosOrdinarios,
    this.recaudacion = const [],
  });

  final String? periodo;
  final String? periodoNombre;
  final int totalUnidades;
  final int unidadesPagadas;
  final double porcentajePagado;
  final int montoRecaudado;
  final int montoEmitido;
  final int montoGastosOrdinarios;
  final List<MetricasRecaudacionDashboard> recaudacion;

  @override
  List<Object?> get props => [
    periodo,
    periodoNombre,
    totalUnidades,
    unidadesPagadas,
    porcentajePagado,
    montoRecaudado,
    montoEmitido,
    montoGastosOrdinarios,
    recaudacion,
  ];
}

class MetricasVotacionesDashboard extends Equatable {
  const MetricasVotacionesDashboard({
    required this.activas,
    required this.programadas,
    required this.cerradas,
    required this.totalVotos,
  });

  final int activas;
  final int programadas;
  final int cerradas;
  final int totalVotos;

  @override
  List<Object?> get props => [activas, programadas, cerradas, totalVotos];
}

class MetricasUnidadesDashboard extends Equatable {
  const MetricasUnidadesDashboard({
    required this.total,
    required this.conResidentes,
    required this.sinResidentes,
  });

  final int total;
  final int conResidentes;
  final int sinResidentes;

  @override
  List<Object?> get props => [total, conResidentes, sinResidentes];
}

class MetricasControlAccesoDashboard extends Equatable {
  const MetricasControlAccesoDashboard({
    required this.visitasEsperadasHoy,
    required this.accesosAbiertos,
  });

  final int visitasEsperadasHoy;
  final int accesosAbiertos;

  @override
  List<Object?> get props => [visitasEsperadasHoy, accesosAbiertos];
}

/// Recaudación de instalaciones extra (pagos de reservas) del mes en curso.
class MetricasRecaudacionReservasDashboard extends Equatable {
  const MetricasRecaudacionReservasDashboard({
    required this.periodo,
    required this.periodoNombre,
    required this.montoRecaudado,
    required this.pagos,
  });

  final String periodo;
  final String periodoNombre;
  final int montoRecaudado;
  final int pagos;

  @override
  List<Object?> get props => [periodo, periodoNombre, montoRecaudado, pagos];
}

class MetricasOperativasDashboard extends Equatable {
  const MetricasOperativasDashboard({
    this.gastosComunes,
    this.votaciones,
    this.unidades,
    this.reservasPendientes,
    this.paquetesPendientes,
    this.publicacionesPendientes,
    this.publicacionesDisponibles,
    this.solicitudesResidentesPendientes,
    this.controlAcceso,
    this.recaudacionReservas,
  });

  final MetricasGastosComunesDashboard? gastosComunes;
  final MetricasVotacionesDashboard? votaciones;
  final MetricasUnidadesDashboard? unidades;
  final int? reservasPendientes;
  final int? paquetesPendientes;
  final int? publicacionesPendientes;
  final int? publicacionesDisponibles;
  final int? solicitudesResidentesPendientes;
  final MetricasControlAccesoDashboard? controlAcceso;
  final MetricasRecaudacionReservasDashboard? recaudacionReservas;

  bool get tieneDatos =>
      gastosComunes != null ||
      votaciones != null ||
      unidades != null ||
      reservasPendientes != null ||
      paquetesPendientes != null ||
      publicacionesPendientes != null ||
      publicacionesDisponibles != null ||
      solicitudesResidentesPendientes != null ||
      controlAcceso != null ||
      recaudacionReservas != null;

  @override
  List<Object?> get props => [
    gastosComunes,
    votaciones,
    unidades,
    reservasPendientes,
    paquetesPendientes,
    publicacionesPendientes,
    publicacionesDisponibles,
    solicitudesResidentesPendientes,
    controlAcceso,
    recaudacionReservas,
  ];
}
