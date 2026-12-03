import '../../domain/entities/conserje.dart';

class ConserjeDto {
  const ConserjeDto({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rut,
    required this.estado,
  });

  final String id;
  final String nombre;
  final String correo;
  final String? rut;
  final String estado;

  factory ConserjeDto.fromJson(Map<String, dynamic> json) {
    return ConserjeDto(
      id: '${json['id'] ?? ''}',
      nombre: '${json['nombre'] ?? ''}',
      correo: '${json['email'] ?? ''}',
      rut: json['rut']?.toString(),
      estado: '${json['estado'] ?? ''}',
    );
  }

  Conserje toEntity() {
    return Conserje(
      id: id,
      nombre: nombre,
      correo: correo,
      rut: rut,
      estado: estado,
    );
  }
}
