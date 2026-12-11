import '../../domain/entities/historial_paqueteria.dart';

class HistorialPaqueteriaDto {
  const HistorialPaqueteriaDto({
    required this.tipo,
    required this.clave,
    required this.tamano,
    required this.generadoEn,
  });

  factory HistorialPaqueteriaDto.fromJson(Map<String, dynamic> json) {
    final generadoEn = json['generado_en'];
    final tamano = json['tamano'];

    return HistorialPaqueteriaDto(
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

  HistorialPaqueteriaGuardado toEntity() {
    return HistorialPaqueteriaGuardado(
      tipo: tipo == 'mensual'
          ? TipoHistorialPaqueteria.mensual
          : TipoHistorialPaqueteria.diario,
      clave: clave,
      tamano: tamano,
      generadoEn: generadoEn,
    );
  }
}
