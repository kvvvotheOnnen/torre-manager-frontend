import '../../domain/entities/historial_cambio_unidad.dart';

class HistorialCambioUnidadDto {
  const HistorialCambioUnidadDto({
    required this.tipo,
    required this.clave,
    required this.tamano,
    required this.generadoEn,
  });

  factory HistorialCambioUnidadDto.fromJson(Map<String, dynamic> json) {
    final generadoEn = json['generado_en'];
    final tamano = json['tamano'];

    return HistorialCambioUnidadDto(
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

  HistorialCambioUnidadGuardado toEntity() {
    return HistorialCambioUnidadGuardado(
      tipo: tipo == 'mensual'
          ? TipoHistorialCambioUnidad.mensual
          : TipoHistorialCambioUnidad.diario,
      clave: clave,
      tamano: tamano,
      generadoEn: generadoEn,
    );
  }
}
