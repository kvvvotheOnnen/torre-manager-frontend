import '../../domain/entities/comunicado.dart';
import '../../domain/entities/tipo_comunicado.dart';

class ComunicadoDto {
  const ComunicadoDto({
    required this.id,
    required this.proyectoId,
    required this.tipo,
    required this.tipoEtiqueta,
    required this.titulo,
    required this.mensaje,
    required this.categoria,
    required this.categoriaEtiqueta,
    required this.destinatarios,
    required this.destinatariosEtiqueta,
    required this.estado,
    required this.estadoEtiqueta,
    required this.archivoUrl,
    required this.archivoNombre,
    required this.archivoMime,
    required this.requiereConfirmacion,
    required this.autorId,
    required this.autorNombre,
    required this.creadoEn,
    required this.resueltoEn,
    required this.puedeResolver,
    required this.puedeEliminar,
    required this.metricas,
  });

  factory ComunicadoDto.fromJson(Map<String, dynamic> json) {
    final tipo = TipoComunicado.desde(json['tipo'] as String?);
    final categoria = CategoriaComunicado.desde(json['categoria'] as String?);
    final destinatarios = DestinatariosComunicado.desde(
      json['destinatarios'] as String?,
    );
    final estado = EstadoComunicado.desde(json['estado'] as String?);

    return ComunicadoDto(
      id: _texto(json['id']),
      proyectoId: _texto(json['proyecto_id']),
      tipo: tipo,
      tipoEtiqueta: _textoOpcional(json['tipo_etiqueta']) ?? tipo.etiqueta,
      titulo: _texto(json['titulo']),
      mensaje: _texto(json['mensaje']),
      categoria: categoria,
      categoriaEtiqueta:
          _textoOpcional(json['categoria_etiqueta']) ?? categoria.etiqueta,
      destinatarios: destinatarios,
      destinatariosEtiqueta:
          _textoOpcional(json['destinatarios_etiqueta']) ??
          destinatarios.etiqueta,
      estado: estado,
      estadoEtiqueta:
          _textoOpcional(json['estado_etiqueta']) ?? estado.etiqueta,
      archivoUrl: _textoOpcional(json['archivo_url']),
      archivoNombre: _textoOpcional(json['archivo_nombre']),
      archivoMime: _textoOpcional(json['archivo_mime']),
      requiereConfirmacion: json['requiere_confirmacion'] == true,
      autorId: _texto(json['autor_id']),
      autorNombre: _textoOpcional(json['autor_nombre']) ?? 'Administración',
      creadoEn: _fecha(json['creado_en']),
      resueltoEn: _fecha(json['resuelto_en']),
      puedeResolver: json['puede_resolver'] == true,
      puedeEliminar: json['puede_eliminar'] == true,
      metricas: _metricas(json['metricas']),
    );
  }

  final String id;
  final String proyectoId;
  final TipoComunicado tipo;
  final String tipoEtiqueta;
  final String titulo;
  final String mensaje;
  final CategoriaComunicado categoria;
  final String categoriaEtiqueta;
  final DestinatariosComunicado destinatarios;
  final String destinatariosEtiqueta;
  final EstadoComunicado estado;
  final String estadoEtiqueta;
  final String? archivoUrl;
  final String? archivoNombre;
  final String? archivoMime;
  final bool requiereConfirmacion;
  final String autorId;
  final String autorNombre;
  final DateTime? creadoEn;
  final DateTime? resueltoEn;
  final bool puedeResolver;
  final bool puedeEliminar;
  final MetricasLectura? metricas;

  Comunicado toEntity() {
    return Comunicado(
      id: id,
      proyectoId: proyectoId,
      tipo: tipo,
      tipoEtiqueta: tipoEtiqueta,
      titulo: titulo,
      mensaje: mensaje,
      categoria: categoria,
      categoriaEtiqueta: categoriaEtiqueta,
      destinatarios: destinatarios,
      destinatariosEtiqueta: destinatariosEtiqueta,
      estado: estado,
      estadoEtiqueta: estadoEtiqueta,
      archivoUrl: archivoUrl,
      archivoNombre: archivoNombre,
      archivoMime: archivoMime,
      requiereConfirmacion: requiereConfirmacion,
      autorId: autorId,
      autorNombre: autorNombre,
      creadoEn: creadoEn,
      resueltoEn: resueltoEn,
      puedeResolver: puedeResolver,
      puedeEliminar: puedeEliminar,
      metricas: metricas,
    );
  }

  static MetricasLectura? _metricas(dynamic valor) {
    if (valor is! Map) return null;
    final mapa = Map<String, dynamic>.from(valor);
    return MetricasLectura(
      totalUnidades: _entero(mapa['total_unidades']),
      unidadesLeidas: _entero(mapa['unidades_leidas']),
      porcentaje: _entero(mapa['porcentaje']),
    );
  }

  static String _texto(dynamic valor) => _textoOpcional(valor) ?? '';

  static String? _textoOpcional(dynamic valor) {
    if (valor == null) return null;
    final texto = '$valor'.trim();
    return texto.isEmpty ? null : texto;
  }

  static int _entero(dynamic valor) {
    if (valor is num) return valor.toInt();
    return int.tryParse('${valor ?? ''}') ?? 0;
  }

  static DateTime? _fecha(dynamic valor) {
    final texto = _textoOpcional(valor);
    return texto == null ? null : DateTime.tryParse(texto);
  }
}
