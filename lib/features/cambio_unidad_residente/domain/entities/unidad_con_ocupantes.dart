import 'package:equatable/equatable.dart';

import 'ocupante_vinculado.dart';

class UnidadConOcupantes extends Equatable {
  const UnidadConOcupantes({
    required this.id,
    required this.identificador,
    required this.disponible,
    required this.ocupantes,
    this.agrupacion,
    this.propietario,
  });

  final String id;
  final String identificador;
  final String? agrupacion;
  final bool disponible;
  final OcupanteVinculado? propietario;
  final List<OcupanteVinculado> ocupantes;

  String get etiqueta {
    final grupo = agrupacion;
    return grupo == null || grupo.isEmpty ? identificador : '$grupo · $identificador';
  }

  String get textoBusqueda => [
    identificador,
    agrupacion ?? '',
    propietario?.usuarioNombre ?? '',
    ...ocupantes.map((ocupante) => ocupante.usuarioNombre),
  ].join(' ');

  @override
  List<Object?> get props => [
    id,
    identificador,
    agrupacion,
    disponible,
    propietario,
    ocupantes,
  ];
}
