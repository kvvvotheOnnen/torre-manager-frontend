import '../../domain/entities/multa_unidad.dart';

class MultaUnidadDto {
  const MultaUnidadDto({
    required this.id,
    required this.proyectoId,
    required this.unidadPrincipalId,
    required this.unidadIdentificador,
    required this.agrupacion,
    required this.monto,
    required this.motivo,
    required this.estado,
    required this.creadoPor,
    required this.creadoEn,
    required this.eliminadaPor,
    required this.eliminadaEn,
    required this.pagadaEn,
  });

  factory MultaUnidadDto.fromJson(Map<String, dynamic> json) {
    return MultaUnidadDto(
      id: '${json['id'] ?? ''}',
      proyectoId: '${json['proyecto_id'] ?? ''}',
      unidadPrincipalId: '${json['unidad_principal_id'] ?? ''}',
      unidadIdentificador: '${json['unidad_identificador'] ?? ''}',
      agrupacion: json['agrupacion']?.toString(),
      monto: _entero(json['monto']),
      motivo: '${json['motivo'] ?? ''}',
      estado: '${json['estado'] ?? 'pendiente'}',
      creadoPor: json['creado_por']?.toString(),
      creadoEn: _fecha(json['creado_en']),
      eliminadaPor: json['eliminada_por']?.toString(),
      eliminadaEn: _fecha(json['eliminada_en']),
      pagadaEn: _fecha(json['pagada_en']),
    );
  }

  final String id;
  final String proyectoId;
  final String unidadPrincipalId;
  final String unidadIdentificador;
  final String? agrupacion;
  final int monto;
  final String motivo;
  final String estado;
  final String? creadoPor;
  final DateTime? creadoEn;
  final String? eliminadaPor;
  final DateTime? eliminadaEn;
  final DateTime? pagadaEn;

  MultaUnidad toEntity() {
    return MultaUnidad(
      id: id,
      proyectoId: proyectoId,
      unidadPrincipalId: unidadPrincipalId,
      unidadIdentificador: unidadIdentificador,
      agrupacion: agrupacion,
      monto: monto,
      motivo: motivo,
      estado: estado,
      creadoPor: creadoPor,
      creadoEn: creadoEn,
      eliminadaPor: eliminadaPor,
      eliminadaEn: eliminadaEn,
      pagadaEn: pagadaEn,
    );
  }
}

int _entero(dynamic valor) {
  if (valor is int) return valor;
  return int.tryParse('$valor') ?? 0;
}

DateTime? _fecha(dynamic valor) {
  if (valor is! String || valor.isEmpty) return null;
  return DateTime.tryParse(valor);
}
