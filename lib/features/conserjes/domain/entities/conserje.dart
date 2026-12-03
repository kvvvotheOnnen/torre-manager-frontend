import 'package:equatable/equatable.dart';

class Conserje extends Equatable {
  const Conserje({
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

  bool get estaActivo => estado == 'activo';

  Conserje copyWith({String? estado}) {
    return Conserje(
      id: id,
      nombre: nombre,
      correo: correo,
      rut: rut,
      estado: estado ?? this.estado,
    );
  }

  @override
  List<Object?> get props => [id, nombre, correo, rut, estado];
}
