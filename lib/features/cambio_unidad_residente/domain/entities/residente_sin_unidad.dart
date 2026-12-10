import 'package:equatable/equatable.dart';

class ResidenteSinUnidad extends Equatable {
  const ResidenteSinUnidad({
    required this.usuarioId,
    required this.nombre,
    required this.email,
    required this.rol,
    this.rut,
  });

  final String usuarioId;
  final String nombre;
  final String email;
  final String? rut;
  final String rol;

  String get rolLegible => switch (rol) {
    'propietario' => 'Propietario',
    'residente' => 'Residente',
    _ => rol,
  };

  String get detalleContacto {
    final partes = <String>[
      if (rut != null && rut!.trim().isNotEmpty) 'RUT ${rut!.trim()}',
      if (email.trim().isNotEmpty) email.trim(),
    ];

    return partes.isEmpty ? 'Sin datos de contacto' : partes.join(' · ');
  }

  @override
  List<Object?> get props => [usuarioId, nombre, email, rut, rol];
}
