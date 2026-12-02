import 'vehiculo_acceso.dart';

class Acceso {
  const Acceso({
    required this.id,
    required this.proyectoId,
    required this.visitaId,
    required this.unidadPrincipalId,
    required this.unidadIdentificador,
    required this.usuarioResidenteId,
    required this.tipoPersona,
    required this.tipoPersonaEtiqueta,
    required this.nombre,
    required this.documento,
    required this.tipoMovimiento,
    required this.registroEntradaId,
    required this.ocurridoAt,
    required this.registradoPorNombre,
    required this.observaciones,
    required this.salidaEn,
    required this.estaDentro,
    required this.vehiculo,
    required this.creadoEn,
  });

  final String id;
  final String proyectoId;
  final String? visitaId;
  final String? unidadPrincipalId;
  final String? unidadIdentificador;
  final String? usuarioResidenteId;
  final String tipoPersona;
  final String tipoPersonaEtiqueta;
  final String nombre;
  final String? documento;
  final String tipoMovimiento;
  final String? registroEntradaId;
  final DateTime ocurridoAt;
  final String? registradoPorNombre;
  final String? observaciones;
  final DateTime? salidaEn;
  final bool estaDentro;
  final VehiculoAcceso? vehiculo;
  final DateTime? creadoEn;

  bool get esEntrada => tipoMovimiento == 'entrada';
  bool get esVisita => tipoPersona == 'visita';
}
