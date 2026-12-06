import '../../domain/entities/unidad_con_ocupantes.dart';
import 'ocupante_vinculado_dto.dart';

class UnidadConOcupantesDto {
  const UnidadConOcupantesDto({
    required this.id,
    required this.identificador,
    required this.disponible,
    required this.ocupantes,
    this.agrupacion,
    this.propietario,
  });

  factory UnidadConOcupantesDto.fromJson(Map<String, dynamic> json) {
    final propietario = json['propietario'];
    final ocupantes = json['ocupantes'] as List<dynamic>? ?? const [];

    return UnidadConOcupantesDto(
      id: _texto(json['id']),
      identificador: _texto(json['identificador']),
      agrupacion: _textoOpcional(json['agrupacion']),
      disponible: json['disponible'] == true,
      propietario: propietario is Map
          ? OcupanteVinculadoDto.fromJson(
              Map<String, dynamic>.from(propietario),
            )
          : null,
      ocupantes: ocupantes
          .whereType<Map>()
          .map(
            (item) => OcupanteVinculadoDto.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false),
    );
  }

  final String id;
  final String identificador;
  final String? agrupacion;
  final bool disponible;
  final OcupanteVinculadoDto? propietario;
  final List<OcupanteVinculadoDto> ocupantes;

  UnidadConOcupantes toEntity() {
    return UnidadConOcupantes(
      id: id,
      identificador: identificador,
      agrupacion: agrupacion,
      disponible: disponible,
      propietario: propietario?.toEntity(),
      ocupantes: ocupantes
          .map((ocupante) => ocupante.toEntity())
          .toList(growable: false),
    );
  }
}

String _texto(Object? valor) => valor?.toString().trim() ?? '';

String? _textoOpcional(Object? valor) {
  final texto = _texto(valor);
  return texto.isEmpty ? null : texto;
}
