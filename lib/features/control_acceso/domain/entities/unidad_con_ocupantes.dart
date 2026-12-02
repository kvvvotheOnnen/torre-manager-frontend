import 'estacionamiento.dart';
import 'ocupante_unidad.dart';

class UnidadConOcupantes {
  const UnidadConOcupantes({
    required this.id,
    required this.identificador,
    required this.agrupacion,
    required this.propietario,
    required this.ocupante,
    required this.estacionamientos,
  });

  final String id;
  final String identificador;
  final String? agrupacion;
  final OcupanteUnidad? propietario;
  final OcupanteUnidad? ocupante;
  final List<Estacionamiento> estacionamientos;

  String get etiqueta =>
      agrupacion == null || agrupacion!.isEmpty
          ? identificador
          : '$agrupacion · $identificador';

  List<OcupanteUnidad> get residentes {
    final resultado = <OcupanteUnidad>[];
    if (propietario != null) resultado.add(propietario!);
    if (ocupante != null &&
        (propietario == null || ocupante!.usuarioId != propietario!.usuarioId)) {
      resultado.add(ocupante!);
    }
    return resultado;
  }
}
