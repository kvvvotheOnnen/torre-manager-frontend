import '../../domain/entities/vehiculo_acceso.dart';
import 'control_acceso_dto_utils.dart';

class VehiculoAccesoDto {
  const VehiculoAccesoDto({
    required this.id,
    required this.unidadPrincipalId,
    required this.unidadIdentificador,
    required this.patente,
    required this.tipoVehiculo,
    required this.tipoVehiculoEtiqueta,
    required this.estacionamientoId,
    required this.estacionamientoIdentificador,
    required this.entradaEn,
    required this.salidaEn,
    required this.vigenciaHasta,
    required this.vencido,
    required this.estaDentro,
  });

  factory VehiculoAccesoDto.fromJson(Map<String, dynamic> json) {
    return VehiculoAccesoDto(
      id: texto(json['id']),
      unidadPrincipalId: textoOpcional(json['unidad_principal_id']),
      unidadIdentificador: textoOpcional(json['unidad_identificador']),
      patente: texto(json['patente']),
      tipoVehiculo: texto(json['tipo_vehiculo']),
      tipoVehiculoEtiqueta: texto(json['tipo_vehiculo_etiqueta']),
      estacionamientoId: textoOpcional(json['estacionamiento_id']),
      estacionamientoIdentificador: textoOpcional(
        json['estacionamiento_identificador'],
      ),
      entradaEn: fechaRequerida(json['entrada_en']),
      salidaEn: fechaOpcional(json['salida_en']),
      vigenciaHasta: fechaOpcional(json['vigencia_hasta']),
      vencido: booleano(json['vencido']),
      estaDentro: booleano(json['esta_dentro']),
    );
  }

  final String id;
  final String? unidadPrincipalId;
  final String? unidadIdentificador;
  final String patente;
  final String tipoVehiculo;
  final String tipoVehiculoEtiqueta;
  final String? estacionamientoId;
  final String? estacionamientoIdentificador;
  final DateTime entradaEn;
  final DateTime? salidaEn;
  final DateTime? vigenciaHasta;
  final bool vencido;
  final bool estaDentro;

  VehiculoAcceso toEntity() {
    return VehiculoAcceso(
      id: id,
      unidadPrincipalId: unidadPrincipalId,
      unidadIdentificador: unidadIdentificador,
      patente: patente,
      tipoVehiculo: tipoVehiculo,
      tipoVehiculoEtiqueta: tipoVehiculoEtiqueta,
      estacionamientoId: estacionamientoId,
      estacionamientoIdentificador: estacionamientoIdentificador,
      entradaEn: entradaEn,
      salidaEn: salidaEn,
      vigenciaHasta: vigenciaHasta,
      vencido: vencido,
      estaDentro: estaDentro,
    );
  }
}
