import 'package:equatable/equatable.dart';

class UnidadMulta extends Equatable {
  const UnidadMulta({
    required this.id,
    required this.identificador,
    this.agrupacion,
  });

  final String id;
  final String identificador;
  final String? agrupacion;

  String get etiqueta {
    final grupo = agrupacion;
    return grupo == null || grupo.isEmpty
        ? identificador
        : '$grupo · $identificador';
  }

  @override
  List<Object?> get props => [id, identificador, agrupacion];
}
