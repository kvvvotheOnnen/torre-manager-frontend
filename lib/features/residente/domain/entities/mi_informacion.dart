import 'package:equatable/equatable.dart';

class UnidadVinculada extends Equatable {
  const UnidadVinculada({
    required this.unidad,
    required this.agrupacion,
    required this.proyectoId,
    required this.tipoVinculo,
    required this.esActual,
    this.fechaInicio,
    this.fechaFin,
  });

  final String unidad;
  final String agrupacion;
  final String proyectoId;
  final String tipoVinculo;
  final bool esActual;
  final String? fechaInicio;
  final String? fechaFin;

  @override
  List<Object?> get props => [
    unidad,
    agrupacion,
    proyectoId,
    tipoVinculo,
    esActual,
    fechaInicio,
    fechaFin,
  ];
}

class MiInformacion extends Equatable {
  const MiInformacion({required this.unidades});

  final List<UnidadVinculada> unidades;

  /// Unidad vigente del residente en el proyecto activo.
  ///
  /// Solo se consideran vínculos actuales; si no hay ninguno, no existe
  /// unidad principal (las históricas no se muestran en "Mi información").
  UnidadVinculada? get unidadPrincipal {
    for (final unidad in unidades) {
      if (unidad.esActual) return unidad;
    }
    return null;
  }

  /// Unidades con vínculo vigente; si se indica proyecto, solo las de ese
  /// proyecto (un propietario puede tener varias, incluso en otros proyectos).
  List<UnidadVinculada> unidadesVigentesEn(String? proyectoId) => unidades
      .where(
        (unidad) =>
            unidad.esActual &&
            (proyectoId == null || unidad.proyectoId == proyectoId),
      )
      .toList();

  String get unidad => unidadPrincipal?.unidad ?? '';
  String get agrupacion => unidadPrincipal?.agrupacion ?? '';

  @override
  List<Object?> get props => [unidades];
}
