import 'package:equatable/equatable.dart';

class ResultadoVotacion extends Equatable {
  const ResultadoVotacion({
    required this.opcionId,
    required this.etiqueta,
    required this.votos,
    required this.porcentaje,
  });

  final String opcionId;
  final String etiqueta;
  final int votos;
  final double porcentaje;

  @override
  List<Object?> get props => [opcionId, etiqueta, votos, porcentaje];
}
