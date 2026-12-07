import 'package:equatable/equatable.dart';

class OpcionVotacion extends Equatable {
  const OpcionVotacion({
    required this.id,
    required this.etiqueta,
    required this.orden,
  });

  final String id;
  final String etiqueta;
  final int orden;

  @override
  List<Object?> get props => [id, etiqueta, orden];
}
