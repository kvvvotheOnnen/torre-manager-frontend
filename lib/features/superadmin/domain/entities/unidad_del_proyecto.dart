import 'package:equatable/equatable.dart';

/// Unidad con vínculo vigente del usuario en un proyecto (p. ej. su depto en
/// ese condominio). Se usa para identificar cada proyecto en el selector.
class UnidadDelProyecto extends Equatable {
  const UnidadDelProyecto({
    required this.unidadPrincipalId,
    required this.unidad,
    this.agrupacion,
    this.tipoVinculo,
  });

  final String unidadPrincipalId;
  final String unidad;
  final String? agrupacion;
  final String? tipoVinculo;

  /// Texto corto: "1203 · Torre A" o solo "1203".
  String get etiqueta {
    final grupo = agrupacion?.trim() ?? '';
    return grupo.isEmpty ? unidad : '$unidad · $grupo';
  }

  @override
  List<Object?> get props => [
    unidadPrincipalId,
    unidad,
    agrupacion,
    tipoVinculo,
  ];
}
