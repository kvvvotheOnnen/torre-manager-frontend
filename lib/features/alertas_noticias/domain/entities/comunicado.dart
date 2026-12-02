import 'package:equatable/equatable.dart';

import 'tipo_comunicado.dart';

class MetricasLectura extends Equatable {
  const MetricasLectura({
    required this.totalUnidades,
    required this.unidadesLeidas,
    required this.porcentaje,
  });

  final int totalUnidades;
  final int unidadesLeidas;
  final int porcentaje;

  @override
  List<Object?> get props => [totalUnidades, unidadesLeidas, porcentaje];
}

class Comunicado extends Equatable {
  const Comunicado({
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

  bool get esAlerta => tipo.esAlerta;
  bool get esNoticia => !esAlerta;
  bool get tieneAdjunto => archivoUrl != null && archivoUrl!.isNotEmpty;
  bool get tieneMetricas => metricas != null;

  @override
  List<Object?> get props => [
    id,
    proyectoId,
    tipo,
    titulo,
    mensaje,
    categoria,
    destinatarios,
    estado,
    archivoUrl,
    archivoNombre,
    requiereConfirmacion,
    autorId,
    autorNombre,
    creadoEn,
    resueltoEn,
    puedeResolver,
    puedeEliminar,
    metricas,
  ];
}
