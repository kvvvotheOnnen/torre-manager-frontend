import '../../domain/entities/ocupante_vinculado.dart';

class OcupanteVinculadoDto {
  const OcupanteVinculadoDto({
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

  factory OcupanteVinculadoDto.fromJson(Map<String, dynamic> json) {
    return OcupanteVinculadoDto(
      vinculoId: _texto(json['id']),
      usuarioId: _texto(json['usuario_id']),
      usuarioNombre: _texto(json['usuario_nombre']),
      usuarioRut: _textoOpcional(json['usuario_rut']),
      usuarioEmail: _textoOpcional(json['usuario_email']),
      unidadPrincipalId: _texto(json['unidad_principal_id']),
      unidad: _texto(json['unidad']),
      agrupacion: _textoOpcional(json['agrupacion']),
      tipoVinculo: _texto(json['tipo_vinculo']),
      fechaInicio: _texto(json['fecha_inicio']),
    );
  }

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

  OcupanteVinculado toEntity() {
    return OcupanteVinculado(
      vinculoId: vinculoId,
      usuarioId: usuarioId,
      usuarioNombre: usuarioNombre,
      usuarioRut: usuarioRut,
      usuarioEmail: usuarioEmail,
      unidadPrincipalId: unidadPrincipalId,
      unidad: unidad,
      agrupacion: agrupacion,
      tipoVinculo: tipoVinculo,
      fechaInicio: fechaInicio,
    );
  }
}

String _texto(Object? valor) => valor?.toString().trim() ?? '';

String? _textoOpcional(Object? valor) {
  final texto = _texto(valor);
  return texto.isEmpty ? null : texto;
}
