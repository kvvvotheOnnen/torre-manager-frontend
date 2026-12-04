import 'package:equatable/equatable.dart';

class OcupanteVinculado extends Equatable {
  const OcupanteVinculado({
    required this.vinculoId,
    required this.usuarioId,
    required this.usuarioNombre,
    required this.unidadPrincipalId,
    required this.unidad,
    required this.tipoVinculo,
    required this.fechaInicio,
    this.usuarioRut,
    this.usuarioEmail,
    this.agrupacion,
  });

  final String vinculoId;
  final String usuarioId;
  final String usuarioNombre;
  final String? usuarioRut;
  final String? usuarioEmail;
  final String unidadPrincipalId;
  final String unidad;
  final String? agrupacion;
  final String tipoVinculo;
  final String fechaInicio;

  String get etiqueta {
    final grupo = agrupacion;
    return grupo == null || grupo.isEmpty ? unidad : '$grupo · $unidad';
  }

  String get tipoLegible => switch (tipoVinculo) {
    'propietario' => 'Propietario',
    'arrendatario' => 'Arrendatario',
    'residente' => 'Residente',
    'familiar' => 'Familiar',
    _ => tipoVinculo,
  };

  @override
  List<Object?> get props => [
    vinculoId,
    usuarioId,
    usuarioNombre,
    usuarioRut,
    usuarioEmail,
    unidadPrincipalId,
    unidad,
    agrupacion,
    tipoVinculo,
    fechaInicio,
  ];
}
