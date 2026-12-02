import '../../domain/entities/ocupante_unidad.dart';
import '../../domain/entities/unidad_con_ocupantes.dart';
import 'control_acceso_dto_utils.dart';
import 'estacionamiento_dto.dart';

class UnidadConOcupantesDto {
  const UnidadConOcupantesDto({
    required this.id,
    required this.identificador,
    required this.agrupacion,
    required this.propietario,
    required this.ocupante,
    required this.estacionamientos,
  });

  factory UnidadConOcupantesDto.fromJson(Map<String, dynamic> json) {
    final propietario = json['propietario'];
    final ocupante = json['ocupante'];
    final estacionamientos = json['estacionamientos'] as List<dynamic>? ?? [];

    return UnidadConOcupantesDto(
      id: texto(json['id']),
      identificador: texto(json['identificador']),
      agrupacion: textoOpcional(json['agrupacion']),
      propietario: propietario is Map
          ? _ocupante(Map<String, dynamic>.from(propietario))
          : null,
      ocupante: ocupante is Map
          ? _ocupante(Map<String, dynamic>.from(ocupante))
          : null,
      estacionamientos: estacionamientos
          .whereType<Map>()
          .map(
            (item) => EstacionamientoDto.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false),
    );
  }

  final String id;
  final String identificador;
  final String? agrupacion;
  final OcupanteUnidad? propietario;
  final OcupanteUnidad? ocupante;
  final List<EstacionamientoDto> estacionamientos;

  UnidadConOcupantes toEntity() {
    return UnidadConOcupantes(
      id: id,
      identificador: identificador,
      agrupacion: agrupacion,
      propietario: propietario,
      ocupante: ocupante,
      estacionamientos: estacionamientos
          .map((dto) => dto.toEntity())
          .toList(growable: false),
    );
  }

  static OcupanteUnidad _ocupante(Map<String, dynamic> json) {
    return OcupanteUnidad(
      usuarioId: texto(json['usuario_id']),
      nombre: texto(json['nombre']),
      tipoVinculo: texto(json['tipo_vinculo']),
    );
  }
}
