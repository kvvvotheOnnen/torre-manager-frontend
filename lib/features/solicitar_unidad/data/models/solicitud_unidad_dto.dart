import '../../../registro_residente/domain/entities/registro_residente.dart';
import '../../domain/entities/solicitud_unidad.dart';

String tipoVinculoApi(TipoVinculoRegistro tipo) => switch (tipo) {
  TipoVinculoRegistro.propietario => 'propietario',
  TipoVinculoRegistro.arrendatario => 'arrendatario',
};

class SolicitudUnidadDTO {
  const SolicitudUnidadDTO({
    required this.proyectoId,
    required this.unidadPrincipalId,
    required this.tipoVinculo,
  });

  final String proyectoId;
  final String unidadPrincipalId;
  final String tipoVinculo;

  factory SolicitudUnidadDTO.fromEntity(SolicitudUnidad solicitud) {
    return SolicitudUnidadDTO(
      proyectoId: solicitud.proyectoId,
      unidadPrincipalId: solicitud.unidadPrincipalId,
      tipoVinculo: tipoVinculoApi(solicitud.tipoVinculo),
    );
  }

  Map<String, dynamic> toJson() => {
    'proyecto_id': int.tryParse(proyectoId) ?? proyectoId,
    'unidad_principal_id': int.tryParse(unidadPrincipalId) ?? unidadPrincipalId,
    'tipo_vinculo': tipoVinculo,
  };
}
