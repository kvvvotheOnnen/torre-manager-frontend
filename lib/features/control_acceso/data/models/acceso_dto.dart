import '../../domain/entities/acceso.dart';
import 'control_acceso_dto_utils.dart';
import 'vehiculo_acceso_dto.dart';

class AccesoDto {
  const AccesoDto({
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

  factory AccesoDto.fromJson(Map<String, dynamic> json) {
    final vehiculo = json['vehiculo'];
    return AccesoDto(
      id: texto(json['id']),
      proyectoId: texto(json['proyecto_id']),
      visitaId: textoOpcional(json['visita_id']),
      unidadPrincipalId: textoOpcional(json['unidad_principal_id']),
      unidadIdentificador: textoOpcional(json['unidad_identificador']),
      usuarioResidenteId: textoOpcional(json['usuario_residente_id']),
      tipoPersona: texto(json['tipo_persona']),
      tipoPersonaEtiqueta: texto(json['tipo_persona_etiqueta']),
      nombre: texto(json['nombre']),
      documento: textoOpcional(json['documento']),
      tipoMovimiento: texto(json['tipo_movimiento']),
      registroEntradaId: textoOpcional(json['registro_entrada_id']),
      ocurridoAt: fechaRequerida(json['ocurrido_at']),
      registradoPorNombre: textoOpcional(json['registrado_por_nombre']),
      observaciones: textoOpcional(json['observaciones']),
      salidaEn: fechaOpcional(json['salida_en']),
      estaDentro: booleano(json['esta_dentro']),
      vehiculo: vehiculo is Map
          ? VehiculoAccesoDto.fromJson(Map<String, dynamic>.from(vehiculo))
          : null,
      creadoEn: fechaOpcional(json['creado_en']),
    );
  }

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
  final VehiculoAccesoDto? vehiculo;
  final DateTime? creadoEn;

  Acceso toEntity() {
    return Acceso(
      id: id,
      proyectoId: proyectoId,
      visitaId: visitaId,
      unidadPrincipalId: unidadPrincipalId,
      unidadIdentificador: unidadIdentificador,
      usuarioResidenteId: usuarioResidenteId,
      tipoPersona: tipoPersona,
      tipoPersonaEtiqueta: tipoPersonaEtiqueta,
      nombre: nombre,
      documento: documento,
      tipoMovimiento: tipoMovimiento,
      registroEntradaId: registroEntradaId,
      ocurridoAt: ocurridoAt,
      registradoPorNombre: registradoPorNombre,
      observaciones: observaciones,
      salidaEn: salidaEn,
      estaDentro: estaDentro,
      vehiculo: vehiculo?.toEntity(),
      creadoEn: creadoEn,
    );
  }
}
