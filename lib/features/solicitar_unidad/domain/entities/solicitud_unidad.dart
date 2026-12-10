import 'package:equatable/equatable.dart';

import '../../../registro_residente/domain/entities/registro_residente.dart';

/// Solicitud de una unidad adicional hecha por un propietario registrado.
class SolicitudUnidad extends Equatable {
  const SolicitudUnidad({
    required this.proyectoId,
    required this.unidadPrincipalId,
    required this.tipoVinculo,
  });

  final String proyectoId;
  final String unidadPrincipalId;
  final TipoVinculoRegistro tipoVinculo;

  @override
  List<Object?> get props => [proyectoId, unidadPrincipalId, tipoVinculo];
}
