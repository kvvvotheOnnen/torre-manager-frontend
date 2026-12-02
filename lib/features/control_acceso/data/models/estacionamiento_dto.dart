import '../../domain/entities/estacionamiento.dart';
import 'control_acceso_dto_utils.dart';

class EstacionamientoDto {
  const EstacionamientoDto({
    required this.id,
    required this.unidadPrincipalId,
    required this.identificador,
    required this.asignacion,
    required this.ocupado,
    required this.disponible,
    required this.patente,
    required this.entradaEn,
    required this.vigenciaHasta,
    required this.vencido,
  });

  factory EstacionamientoDto.fromJson(Map<String, dynamic> json) {
    return EstacionamientoDto(
      id: texto(json['id']),
      unidadPrincipalId: textoOpcional(json['unidad_principal_id']),
      identificador: texto(json['identificador']),
      asignacion: textoOpcional(json['asignacion']),
      ocupado: booleano(json['ocupado']),
      disponible: booleano(json['disponible']),
      patente: textoOpcional(json['patente']),
      entradaEn: fechaOpcional(json['entrada_en']),
      vigenciaHasta: fechaOpcional(json['vigencia_hasta']),
      vencido: booleano(json['vencido']),
    );
  }

  final String id;
  final String? unidadPrincipalId;
  final String identificador;
  final String? asignacion;
  final bool ocupado;
  final bool disponible;
  final String? patente;
  final DateTime? entradaEn;
  final DateTime? vigenciaHasta;
  final bool vencido;

  Estacionamiento toEntity() {
    return Estacionamiento(
      id: id,
      unidadPrincipalId: unidadPrincipalId,
      identificador: identificador,
      asignacion: asignacion,
      ocupado: ocupado,
      disponible: disponible,
      patente: patente,
      entradaEn: entradaEn,
      vigenciaHasta: vigenciaHasta,
      vencido: vencido,
    );
  }
}
