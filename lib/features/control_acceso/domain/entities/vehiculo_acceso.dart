class VehiculoAcceso {
  const VehiculoAcceso({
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

  bool get esVisita => tipoVehiculo == 'visita';
}
