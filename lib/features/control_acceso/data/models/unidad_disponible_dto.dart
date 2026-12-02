import '../../domain/entities/unidad_disponible.dart';
import 'control_acceso_dto_utils.dart';

class UnidadDisponibleDto {
  const UnidadDisponibleDto({
    required this.id,
    required this.identificador,
    required this.agrupacion,
  });

  factory UnidadDisponibleDto.fromJson(Map<String, dynamic> json) {
    return UnidadDisponibleDto(
      id: texto(json['unidad_principal_id'] ?? json['id']),
      identificador: texto(json['unidad'] ?? json['identificador']),
      agrupacion: textoOpcional(json['agrupacion']),
    );
  }

  final String id;
  final String identificador;
  final String? agrupacion;

  UnidadDisponible toEntity() {
    return UnidadDisponible(
      id: id,
      identificador: identificador,
      agrupacion: agrupacion,
    );
  }
}
