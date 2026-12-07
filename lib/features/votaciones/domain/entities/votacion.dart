import 'package:equatable/equatable.dart';

import 'estado_votacion.dart';
import 'opcion_votacion.dart';
import 'resultado_votacion.dart';

class Votacion extends Equatable {
  const Votacion({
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

  bool get resultadosVisibles => resultados != null;

  OpcionVotacion? get miOpcion {
    for (final opcion in opciones) {
      if (opcion.id == miOpcionId) return opcion;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    titulo,
    descripcion,
    fechaInicio,
    fechaFin,
    estado,
    opciones,
    totalVotos,
    puedeVotar,
    yaVoto,
    miOpcionId,
    resultados,
    creadoEn,
  ];
}
