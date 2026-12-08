import 'package:equatable/equatable.dart';

class DeudaResidenteDashboard extends Equatable {
  const DeudaResidenteDashboard({
    required this.totalPendiente,
    required this.tieneDeuda,
  });

  final int totalPendiente;
  final bool tieneDeuda;

  @override
  List<Object?> get props => [totalPendiente, tieneDeuda];
}

class ProximoGastoComunDashboard extends Equatable {
  const ProximoGastoComunDashboard({
    required this.periodo,
    required this.periodoNombre,
    required this.fechaGeneracion,
    required this.monto,
  });

  final String periodo;
  final String periodoNombre;
  final DateTime? fechaGeneracion;
  final int monto;

  @override
  List<Object?> get props => [periodo, periodoNombre, fechaGeneracion, monto];
}

class NoticiaResumenDashboard extends Equatable {
  const NoticiaResumenDashboard({
    required this.id,
    required this.titulo,
    required this.creadoEn,
  });

  final String id;
  final String titulo;
  final DateTime? creadoEn;

  @override
  List<Object?> get props => [id, titulo, creadoEn];
}

enum EstadoVisualVotacion {
  vigente,
  porCaducar,
  finalizada;

  static EstadoVisualVotacion desde(String valor) {
    return switch (valor) {
      'por_caducar' => EstadoVisualVotacion.porCaducar,
      'finalizada' => EstadoVisualVotacion.finalizada,
      _ => EstadoVisualVotacion.vigente,
    };
  }

  bool get esFinalizada => this == EstadoVisualVotacion.finalizada;
}

class VotacionResumenDashboard extends Equatable {
  const VotacionResumenDashboard({
    required this.id,
    required this.titulo,
    required this.fechaFin,
    required this.estadoVisual,
    required this.diasRestantes,
  });

  final String id;
  final String titulo;
  final DateTime? fechaFin;
  final EstadoVisualVotacion estadoVisual;
  final int diasRestantes;

  @override
  List<Object?> get props => [
    id,
    titulo,
    fechaFin,
    estadoVisual,
    diasRestantes,
  ];
}

class ResumenDashboardResidente extends Equatable {
  const ResumenDashboardResidente({
    this.deudas,
    this.proximoGastoComun,
    this.noticias = const [],
    this.votaciones = const [],
  });

  final DeudaResidenteDashboard? deudas;
  final ProximoGastoComunDashboard? proximoGastoComun;
  final List<NoticiaResumenDashboard> noticias;
  final List<VotacionResumenDashboard> votaciones;

  bool get tieneDatos =>
      deudas != null ||
      proximoGastoComun != null ||
      noticias.isNotEmpty ||
      votaciones.isNotEmpty;

  @override
  List<Object?> get props => [deudas, proximoGastoComun, noticias, votaciones];
}
