import '../../domain/entities/metricas_operativas_dashboard.dart';

class MetricasRecaudacionDashboardDto {
  const MetricasRecaudacionDashboardDto({
    required this.periodo,
    required this.nombre,
    required this.montoRecaudado,
    required this.unidadesPagadas,
    required this.totalUnidades,
  });

  factory MetricasRecaudacionDashboardDto.fromJson(Map<String, dynamic> json) {
    return MetricasRecaudacionDashboardDto(
      periodo: '${json['periodo'] ?? ''}',
      nombre: '${json['nombre'] ?? ''}',
      montoRecaudado: _int(json['monto_recaudado']),
      unidadesPagadas: _int(json['unidades_pagadas']),
      totalUnidades: _int(json['total_unidades']),
    );
  }

  final String periodo;
  final String nombre;
  final int montoRecaudado;
  final int unidadesPagadas;
  final int totalUnidades;

  MetricasRecaudacionDashboard toEntity() {
    return MetricasRecaudacionDashboard(
      periodo: periodo,
      nombre: nombre,
      montoRecaudado: montoRecaudado,
      unidadesPagadas: unidadesPagadas,
      totalUnidades: totalUnidades,
    );
  }
}

class MetricasGastosComunesDashboardDto {
  const MetricasGastosComunesDashboardDto({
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

  factory MetricasGastosComunesDashboardDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return MetricasGastosComunesDashboardDto(
      periodo: _stringOrNull(json['periodo']),
      periodoNombre: _stringOrNull(json['periodo_nombre']),
      totalUnidades: _int(json['total_unidades']),
      unidadesPagadas: _int(json['unidades_pagadas']),
      porcentajePagado: _double(json['porcentaje_pagado']),
      montoRecaudado: _int(json['monto_recaudado']),
      montoEmitido: _int(json['monto_emitido']),
      montoGastosOrdinarios: _int(json['monto_gastos_ordinarios']),
      recaudacion: (json['recaudacion'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (item) => MetricasRecaudacionDashboardDto.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }

  final String? periodo;
  final String? periodoNombre;
  final int totalUnidades;
  final int unidadesPagadas;
  final double porcentajePagado;
  final int montoRecaudado;
  final int montoEmitido;
  final int montoGastosOrdinarios;
  final List<MetricasRecaudacionDashboardDto> recaudacion;

  MetricasGastosComunesDashboard toEntity() {
    return MetricasGastosComunesDashboard(
      periodo: periodo,
      periodoNombre: periodoNombre,
      totalUnidades: totalUnidades,
      unidadesPagadas: unidadesPagadas,
      porcentajePagado: porcentajePagado,
      montoRecaudado: montoRecaudado,
      montoEmitido: montoEmitido,
      montoGastosOrdinarios: montoGastosOrdinarios,
      recaudacion: recaudacion.map((punto) => punto.toEntity()).toList(),
    );
  }
}

class MetricasVotacionesDashboardDto {
  const MetricasVotacionesDashboardDto({
    required this.activas,
    required this.programadas,
    required this.cerradas,
    required this.totalVotos,
  });

  factory MetricasVotacionesDashboardDto.fromJson(Map<String, dynamic> json) {
    return MetricasVotacionesDashboardDto(
      activas: _int(json['activas']),
      programadas: _int(json['programadas']),
      cerradas: _int(json['cerradas']),
      totalVotos: _int(json['total_votos']),
    );
  }

  final int activas;
  final int programadas;
  final int cerradas;
  final int totalVotos;

  MetricasVotacionesDashboard toEntity() {
    return MetricasVotacionesDashboard(
      activas: activas,
      programadas: programadas,
      cerradas: cerradas,
      totalVotos: totalVotos,
    );
  }
}

class MetricasUnidadesDashboardDto {
  const MetricasUnidadesDashboardDto({
    required this.total,
    required this.conResidentes,
    required this.sinResidentes,
  });

  factory MetricasUnidadesDashboardDto.fromJson(Map<String, dynamic> json) {
    return MetricasUnidadesDashboardDto(
      total: _int(json['total']),
      conResidentes: _int(json['con_residentes']),
      sinResidentes: _int(json['sin_residentes']),
    );
  }

  final int total;
  final int conResidentes;
  final int sinResidentes;

  MetricasUnidadesDashboard toEntity() {
    return MetricasUnidadesDashboard(
      total: total,
      conResidentes: conResidentes,
      sinResidentes: sinResidentes,
    );
  }
}

class MetricasControlAccesoDashboardDto {
  const MetricasControlAccesoDashboardDto({
    required this.visitasEsperadasHoy,
    required this.accesosAbiertos,
  });

  factory MetricasControlAccesoDashboardDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return MetricasControlAccesoDashboardDto(
      visitasEsperadasHoy: _int(json['visitas_esperadas_hoy']),
      accesosAbiertos: _int(json['accesos_abiertos']),
    );
  }

  final int visitasEsperadasHoy;
  final int accesosAbiertos;

  MetricasControlAccesoDashboard toEntity() {
    return MetricasControlAccesoDashboard(
      visitasEsperadasHoy: visitasEsperadasHoy,
      accesosAbiertos: accesosAbiertos,
    );
  }
}

class MetricasRecaudacionReservasDashboardDto {
  const MetricasRecaudacionReservasDashboardDto({
    required this.periodo,
    required this.periodoNombre,
    required this.montoRecaudado,
    required this.pagos,
  });

  factory MetricasRecaudacionReservasDashboardDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return MetricasRecaudacionReservasDashboardDto(
      periodo: _stringOrNull(json['periodo']) ?? '',
      periodoNombre: _stringOrNull(json['periodo_nombre']) ?? '',
      montoRecaudado: _int(json['monto_recaudado']),
      pagos: _int(json['pagos']),
    );
  }

  final String periodo;
  final String periodoNombre;
  final int montoRecaudado;
  final int pagos;

  MetricasRecaudacionReservasDashboard toEntity() {
    return MetricasRecaudacionReservasDashboard(
      periodo: periodo,
      periodoNombre: periodoNombre,
      montoRecaudado: montoRecaudado,
      pagos: pagos,
    );
  }
}

class MetricasOperativasDashboardDto {
  const MetricasOperativasDashboardDto({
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

  factory MetricasOperativasDashboardDto.fromJson(Map<String, dynamic> json) {
    return MetricasOperativasDashboardDto(
      gastosComunes: _mapOrNull(
        json['gastos_comunes'],
        MetricasGastosComunesDashboardDto.fromJson,
      ),
      votaciones: _mapOrNull(
        json['votaciones'],
        MetricasVotacionesDashboardDto.fromJson,
      ),
      unidades: _mapOrNull(
        json['unidades'],
        MetricasUnidadesDashboardDto.fromJson,
      ),
      reservasPendientes: _intOrNull(json['reservas_pendientes']),
      paquetesPendientes: _intOrNull(json['paquetes_pendientes']),
      publicacionesPendientes: _intOrNull(json['publicaciones_pendientes']),
      publicacionesDisponibles: _intOrNull(json['publicaciones_disponibles']),
      solicitudesResidentesPendientes: _intOrNull(
        json['solicitudes_residentes_pendientes'],
      ),
      controlAcceso: _mapOrNull(
        json['control_acceso'],
        MetricasControlAccesoDashboardDto.fromJson,
      ),
      recaudacionReservas: _mapOrNull(
        json['recaudacion_reservas'],
        MetricasRecaudacionReservasDashboardDto.fromJson,
      ),
    );
  }

  final MetricasGastosComunesDashboardDto? gastosComunes;
  final MetricasVotacionesDashboardDto? votaciones;
  final MetricasUnidadesDashboardDto? unidades;
  final int? reservasPendientes;
  final int? paquetesPendientes;
  final int? publicacionesPendientes;
  final int? publicacionesDisponibles;
  final int? solicitudesResidentesPendientes;
  final MetricasControlAccesoDashboardDto? controlAcceso;
  final MetricasRecaudacionReservasDashboardDto? recaudacionReservas;

  MetricasOperativasDashboard toEntity() {
    return MetricasOperativasDashboard(
      gastosComunes: gastosComunes?.toEntity(),
      votaciones: votaciones?.toEntity(),
      unidades: unidades?.toEntity(),
      reservasPendientes: reservasPendientes,
      paquetesPendientes: paquetesPendientes,
      publicacionesPendientes: publicacionesPendientes,
      publicacionesDisponibles: publicacionesDisponibles,
      solicitudesResidentesPendientes: solicitudesResidentesPendientes,
      controlAcceso: controlAcceso?.toEntity(),
      recaudacionReservas: recaudacionReservas?.toEntity(),
    );
  }
}

T? _mapOrNull<T>(dynamic valor, T Function(Map<String, dynamic>) constructor) {
  if (valor is! Map) return null;
  return constructor(Map<String, dynamic>.from(valor));
}

String? _stringOrNull(dynamic valor) {
  if (valor == null) return null;
  final texto = '$valor';
  return texto.isEmpty ? null : texto;
}

int _int(dynamic valor) {
  if (valor is num) return valor.toInt();
  return int.tryParse('$valor') ?? 0;
}

int? _intOrNull(dynamic valor) {
  if (valor == null) return null;
  if (valor is num) return valor.toInt();
  return int.tryParse('$valor');
}

double _double(dynamic valor) {
  if (valor is num) return valor.toDouble();
  return double.tryParse('$valor') ?? 0;
}
