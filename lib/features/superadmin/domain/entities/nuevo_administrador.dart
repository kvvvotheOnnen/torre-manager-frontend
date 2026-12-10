import 'package:equatable/equatable.dart';

class NuevoAdministrador extends Equatable {
  const NuevoAdministrador({
    required this.nombre,
    required this.correo,
    required this.password,
  });

  final String nombre;
  final String correo;
  final String password;

  @override
  List<Object?> get props => [nombre, correo, password];
}
