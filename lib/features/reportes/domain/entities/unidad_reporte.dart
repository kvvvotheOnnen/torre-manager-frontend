import 'package:equatable/equatable.dart';

/// Unidad que el administrador puede elegir para un reporte.
class UnidadReporte extends Equatable {
  const UnidadReporte({required this.id, required this.etiqueta});

  final String id;

  /// Agrupación e identificador, p. ej. `Torre A - 101`.
  final String etiqueta;

  @override
  List<Object?> get props => [id, etiqueta];
}
