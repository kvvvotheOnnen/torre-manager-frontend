import '../../domain/entities/resumen_dashboard_residente.dart';

class DeudaResidenteDashboardDto {
  const DeudaResidenteDashboardDto({
    required this.totalPendiente,
    required this.tieneDeuda,
  });

  factory DeudaResidenteDashboardDto.fromJson(Map<String, dynamic> json) {
    return DeudaResidenteDashboardDto(
      totalPendiente: _int(json['total_pendiente']),
      tieneDeuda: json['tiene_deuda'] == true,
    );
  }

  final int totalPendiente;
  final bool tieneDeuda;

  DeudaResidenteDashboard toEntity() {
    return DeudaResidenteDashboard(
      totalPendiente: totalPendiente,
      tieneDeuda: tieneDeuda,
    );
  }
}

class ProximoGastoComunDashboardDto {
  const ProximoGastoComunDashboardDto({
    required this.periodo,
    required this.periodoNombre,
    required this.fechaGeneracion,
    required this.monto,
  });

  factory ProximoGastoComunDashboardDto.fromJson(Map<String, dynamic> json) {
    return ProximoGastoComunDashboardDto(
      periodo: '${json['periodo'] ?? ''}',
      periodoNombre: '${json['periodo_nombre'] ?? ''}',
      fechaGeneracion: DateTime.tryParse('${json['fecha_generacion'] ?? ''}'),
      monto: _int(json['monto']),
    );
  }

  final String periodo;
  final String periodoNombre;
  final DateTime? fechaGeneracion;
  final int monto;

  ProximoGastoComunDashboard toEntity() {
    return ProximoGastoComunDashboard(
      periodo: periodo,
      periodoNombre: periodoNombre,
      fechaGeneracion: fechaGeneracion,
      monto: monto,
    );
  }
}

class NoticiaResumenDashboardDto {
  const NoticiaResumenDashboardDto({
    required this.id,
    required this.titulo,
    required this.creadoEn,
  });

  factory NoticiaResumenDashboardDto.fromJson(Map<String, dynamic> json) {
    return NoticiaResumenDashboardDto(
      id: '${json['id'] ?? ''}',
      titulo: '${json['titulo'] ?? ''}',
      creadoEn: DateTime.tryParse('${json['creado_en'] ?? ''}'),
    );
  }

  final String id;
  final String titulo;
  final DateTime? creadoEn;

  NoticiaResumenDashboard toEntity() {
    return NoticiaResumenDashboard(id: id, titulo: titulo, creadoEn: creadoEn);
  }
}

class VotacionResumenDashboardDto {
  const VotacionResumenDashboardDto({
    required this.id,
    required this.titulo,
    required this.fechaFin,
    required this.estadoVisual,
    required this.diasRestantes,
  });

  factory VotacionResumenDashboardDto.fromJson(Map<String, dynamic> json) {
    return VotacionResumenDashboardDto(
      id: '${json['id'] ?? ''}',
      titulo: '${json['titulo'] ?? ''}',
      fechaFin: DateTime.tryParse('${json['fecha_fin'] ?? ''}'),
      estadoVisual: EstadoVisualVotacion.desde(
        '${json['estado_visual'] ?? ''}',
      ),
      diasRestantes: _int(json['dias_restantes']),
    );
  }

  final String id;
  final String titulo;
  final DateTime? fechaFin;
  final EstadoVisualVotacion estadoVisual;
  final int diasRestantes;

  VotacionResumenDashboard toEntity() {
    return VotacionResumenDashboard(
      id: id,
      titulo: titulo,
      fechaFin: fechaFin,
      estadoVisual: estadoVisual,
      diasRestantes: diasRestantes,
    );
  }
}

class ResumenDashboardResidenteDto {
  const ResumenDashboardResidenteDto({
    this.deudas,
    this.proximoGastoComun,
    this.noticias = const [],
    this.votaciones = const [],
  });

  factory ResumenDashboardResidenteDto.fromJson(Map<String, dynamic> json) {
    final deudas = json['deudas_pendientes'];
    final proximo = json['proximo_gasto_comun'];

    return ResumenDashboardResidenteDto(
      deudas: deudas is Map
          ? DeudaResidenteDashboardDto.fromJson(
              Map<String, dynamic>.from(deudas),
            )
          : null,
      proximoGastoComun: proximo is Map
          ? ProximoGastoComunDashboardDto.fromJson(
              Map<String, dynamic>.from(proximo),
            )
          : null,
      noticias: (json['noticias'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (item) => NoticiaResumenDashboardDto.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      votaciones: (json['votaciones'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (item) => VotacionResumenDashboardDto.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }

  final DeudaResidenteDashboardDto? deudas;
  final ProximoGastoComunDashboardDto? proximoGastoComun;
  final List<NoticiaResumenDashboardDto> noticias;
  final List<VotacionResumenDashboardDto> votaciones;

  ResumenDashboardResidente toEntity() {
    return ResumenDashboardResidente(
      deudas: deudas?.toEntity(),
      proximoGastoComun: proximoGastoComun?.toEntity(),
      noticias: noticias.map((noticia) => noticia.toEntity()).toList(),
      votaciones: votaciones.map((votacion) => votacion.toEntity()).toList(),
    );
  }
}

int _int(dynamic valor) {
  if (valor is num) return valor.toInt();
  return int.tryParse('$valor') ?? 0;
}
