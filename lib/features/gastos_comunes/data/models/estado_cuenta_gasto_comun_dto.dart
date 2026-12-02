import '../../domain/entities/estado_cuenta_gasto_comun.dart';
import '../../domain/entities/multa_gasto_comun.dart';
import 'boleta_gasto_comun_dto.dart';
import 'pago_gasto_comun_dto.dart';

class EstadoCuentaGastoComunDto {
  const EstadoCuentaGastoComunDto({
    required this.boletas,
    required this.pagos,
    required this.multasTotal,
    required this.multasDetalle,
    required this.atrasos,
    required this.atrasosTotal,
    required this.totalPendiente,
    required this.totalPagado,
  });

  factory EstadoCuentaGastoComunDto.fromJson(Map<String, dynamic> json) {
    final multas = json['multas'] is Map
        ? Map<String, dynamic>.from(json['multas'] as Map)
        : const <String, dynamic>{};
    final atrasos = json['atrasos'] is Map
        ? Map<String, dynamic>.from(json['atrasos'] as Map)
        : const <String, dynamic>{};
    final resumen = json['resumen'] is Map
        ? Map<String, dynamic>.from(json['resumen'] as Map)
        : const <String, dynamic>{};

    return EstadoCuentaGastoComunDto(
      boletas: _boletas(json['boletas']),
      pagos: _pagos(json['pagos']),
      multasTotal: _entero(multas['total']),
      multasDetalle: _multas(multas['detalle']),
      atrasos: _boletas(atrasos['boletas']),
      atrasosTotal: _entero(atrasos['total']),
      totalPendiente: _entero(resumen['total_pendiente']),
      totalPagado: _entero(resumen['total_pagado']),
    );
  }

  final List<BoletaGastoComunDto> boletas;
  final List<PagoGastoComunDto> pagos;
  final int multasTotal;
  final List<MultaGastoComun> multasDetalle;
  final List<BoletaGastoComunDto> atrasos;
  final int atrasosTotal;
  final int totalPendiente;
  final int totalPagado;

  EstadoCuentaGastoComun toEntity() {
    return EstadoCuentaGastoComun(
      boletas: boletas.map((boleta) => boleta.toEntity()).toList(),
      pagos: pagos.map((pago) => pago.toEntity()).toList(),
      multasTotal: multasTotal,
      multasDetalle: multasDetalle,
      atrasos: atrasos.map((boleta) => boleta.toEntity()).toList(),
      atrasosTotal: atrasosTotal,
      totalPendiente: totalPendiente,
      totalPagado: totalPagado,
    );
  }
}

List<BoletaGastoComunDto> _boletas(dynamic valor) {
  return (valor as List<dynamic>? ?? const [])
      .whereType<Map>()
      .map(
        (item) => BoletaGastoComunDto.fromJson(Map<String, dynamic>.from(item)),
      )
      .toList();
}

List<PagoGastoComunDto> _pagos(dynamic valor) {
  return (valor as List<dynamic>? ?? const [])
      .whereType<Map>()
      .map(
        (item) => PagoGastoComunDto.fromJson(Map<String, dynamic>.from(item)),
      )
      .toList();
}

List<MultaGastoComun> _multas(dynamic valor) {
  return (valor as List<dynamic>? ?? const [])
      .whereType<Map>()
      .map(
        (item) => MultaGastoComun(
          descripcion: '${item['descripcion'] ?? ''}',
          monto: _entero(item['monto']),
          periodo: '${item['periodo'] ?? ''}',
        ),
      )
      .toList();
}

int _entero(dynamic valor) {
  if (valor is int) return valor;
  return int.tryParse('$valor') ?? 0;
}
