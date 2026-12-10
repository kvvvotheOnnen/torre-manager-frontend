import '../../domain/entities/reporte_pagos_guardado.dart';

class ReportePagosGuardadoDto {
  const ReportePagosGuardadoDto({
    required this.tipo,
    required this.clave,
    required this.tamano,
    required this.generadoEn,
  });

  factory ReportePagosGuardadoDto.fromJson(Map<String, dynamic> json) {
    final generadoEn = json['generado_en'];
    final tamano = json['tamano'];

    return ReportePagosGuardadoDto(
      tipo: '${json['tipo'] ?? ''}',
      clave: '${json['clave'] ?? ''}',
      tamano: tamano is int ? tamano : int.tryParse('${tamano ?? ''}'),
      generadoEn: generadoEn is String && generadoEn.isNotEmpty
          ? DateTime.tryParse(generadoEn)
          : null,
    );
  }

  final String tipo;
  final String clave;
  final int? tamano;
  final DateTime? generadoEn;

  ReportePagosGuardado toEntity() {
    return ReportePagosGuardado(
      tipo: tipo == 'diario'
          ? TipoReportePagos.diario
          : TipoReportePagos.mensual,
      clave: clave,
      tamano: tamano,
      generadoEn: generadoEn,
    );
  }
}
