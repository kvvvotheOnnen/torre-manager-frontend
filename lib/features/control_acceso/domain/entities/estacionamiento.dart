class Estacionamiento {
  const Estacionamiento({
    required this.id,
    required this.unidadPrincipalId,
    required this.identificador,
    required this.asignacion,
    required this.ocupado,
    required this.disponible,
    required this.patente,
    required this.entradaEn,
    required this.vigenciaHasta,
    required this.vencido,
  });

  final String id;
  final String? unidadPrincipalId;
  final String identificador;
  final String? asignacion;
  final bool ocupado;
  final bool disponible;
  final String? patente;
  final DateTime? entradaEn;
  final DateTime? vigenciaHasta;
  final bool vencido;

  bool get esVisita => asignacion == 'visita';
  bool get esDeUnidad => asignacion == 'departamento';
}
