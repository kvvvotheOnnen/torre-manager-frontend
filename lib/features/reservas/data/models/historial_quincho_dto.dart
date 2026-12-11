import '../../domain/entities/historial_quincho.dart';

class HistorialQuinchoDto {
  const HistorialQuinchoDto({
    required this.tipo,
    required this.clave,
    required this.tamano,
    required this.generadoEn,
  });

  factory HistorialQuinchoDto.fromJson(Map<String, dynamic> json) {
    final generadoEn = json['generado_en'];
    final tamano = json['tamano'];

    return HistorialQuinchoDto(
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

  HistorialQuinchoGuardado toEntity() {
    return HistorialQuinchoGuardado(
      tipo: tipo == 'mensual'
          ? TipoHistorialQuincho.mensual
          : TipoHistorialQuincho.diario,
      clave: clave,
      tamano: tamano,
      generadoEn: generadoEn,
    );
  }
}
