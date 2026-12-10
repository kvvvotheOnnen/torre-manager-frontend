import '../../domain/entities/residente_sin_unidad.dart';

class ResidenteSinUnidadDto {
  const ResidenteSinUnidadDto({
    required this.usuarioId,
    required this.nombre,
    required this.email,
    required this.rol,
    this.rut,
  });

  factory ResidenteSinUnidadDto.fromJson(Map<String, dynamic> json) {
    return ResidenteSinUnidadDto(
      usuarioId: _texto(json['usuario_id']),
      nombre: _texto(json['nombre']),
      email: _texto(json['email']),
      rut: _textoOpcional(json['rut']),
      rol: _texto(json['rol']),
    );
  }

  final String usuarioId;
  final String nombre;
  final String email;
  final String? rut;
  final String rol;

  ResidenteSinUnidad toEntity() {
    return ResidenteSinUnidad(
      usuarioId: usuarioId,
      nombre: nombre,
      email: email,
      rut: rut,
      rol: rol,
    );
  }
}

String _texto(Object? valor) => valor?.toString().trim() ?? '';

String? _textoOpcional(Object? valor) {
  final texto = _texto(valor);
  return texto.isEmpty ? null : texto;
}
