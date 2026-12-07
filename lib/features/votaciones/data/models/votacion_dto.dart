import '../../domain/entities/estado_votacion.dart';
import '../../domain/entities/opcion_votacion.dart';
import '../../domain/entities/resultado_votacion.dart';
import '../../domain/entities/votacion.dart';

class VotacionDto {
  const VotacionDto({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.fechaInicio,
    required this.fechaFin,
    required this.estado,
    required this.opciones,
    required this.totalVotos,
    required this.puedeVotar,
    required this.yaVoto,
    required this.miOpcionId,
    required this.resultados,
    required this.creadoEn,
  });

  factory VotacionDto.fromJson(Map<String, dynamic> json) {
    final opciones = (json['opciones'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (item) => OpcionVotacion(
            id: '${item['id'] ?? ''}',
            etiqueta: '${item['etiqueta'] ?? ''}',
            orden: (item['orden'] as num?)?.toInt() ?? 0,
          ),
        )
        .toList();

    final resultadosJson = json['resultados'] as List<dynamic>?;

    return VotacionDto(
      id: '${json['id'] ?? ''}',
      titulo: '${json['titulo'] ?? ''}',
      descripcion: '${json['descripcion'] ?? ''}',
      fechaInicio: DateTime.tryParse('${json['fecha_inicio'] ?? ''}'),
      fechaFin: DateTime.tryParse('${json['fecha_fin'] ?? ''}'),
      estado: EstadoVotacion.desde('${json['estado'] ?? ''}'),
      opciones: opciones,
      totalVotos: (json['total_votos'] as num?)?.toInt() ?? 0,
      puedeVotar: json['puede_votar'] == true,
      yaVoto: json['ya_voto'] == true,
      miOpcionId: json['mi_opcion_id']?.toString(),
      resultados: resultadosJson
          ?.whereType<Map>()
          .map(
            (item) => ResultadoVotacion(
              opcionId: '${item['opcion_id'] ?? ''}',
              etiqueta: '${item['etiqueta'] ?? ''}',
              votos: (item['votos'] as num?)?.toInt() ?? 0,
              porcentaje: (item['porcentaje'] as num?)?.toDouble() ?? 0.0,
            ),
          )
          .toList(),
      creadoEn: DateTime.tryParse('${json['creado_en'] ?? ''}'),
    );
  }

  final String id;
  final String titulo;
  final String descripcion;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  final EstadoVotacion estado;
  final List<OpcionVotacion> opciones;
  final int totalVotos;
  final bool puedeVotar;
  final bool yaVoto;
  final String? miOpcionId;
  final List<ResultadoVotacion>? resultados;
  final DateTime? creadoEn;

  Votacion toEntity() {
    return Votacion(
      id: id,
      titulo: titulo,
      descripcion: descripcion,
      fechaInicio: fechaInicio,
      fechaFin: fechaFin,
      estado: estado,
      opciones: opciones,
      totalVotos: totalVotos,
      puedeVotar: puedeVotar,
      yaVoto: yaVoto,
      miOpcionId: miOpcionId,
      resultados: resultados,
      creadoEn: creadoEn,
    );
  }
}
