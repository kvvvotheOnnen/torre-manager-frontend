import 'package:equatable/equatable.dart';

import 'categoria_producto.dart';
import 'condicion_producto.dart';
import 'estado_publicacion.dart';

class PublicacionMarketplace extends Equatable {
  const PublicacionMarketplace({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.precio,
    required this.categoria,
    required this.condicion,
    required this.estado,
    required this.fotoUrl,
    required this.esMia,
    required this.esFavorita,
    required this.puedeEditar,
    required this.puedeEliminar,
    required this.puedeRetirar,
    required this.puedeMarcarVendida,
    required this.contactoDisponible,
    required this.vendidoEn,
    required this.motivoEliminacion,
    required this.eliminadoPorRol,
    required this.eliminadoEn,
    required this.motivoRechazo,
    required this.rechazadoEn,
    required this.creadoEn,
    this.actualizadoEn,
    this.fechaOperacionRegistrada,
  });

  final String id;
  final String titulo;
  final String descripcion;
  final int precio;
  final CategoriaProducto categoria;
  final CondicionProducto condicion;
  final EstadoPublicacion estado;
  final String? fotoUrl;
  final bool esMia;
  final bool esFavorita;
  final bool puedeEditar;
  final bool puedeEliminar;
  final bool puedeRetirar;
  final bool puedeMarcarVendida;
  final bool contactoDisponible;
  final DateTime? vendidoEn;
  final String? motivoEliminacion;
  final String? eliminadoPorRol;
  final DateTime? eliminadoEn;
  final String? motivoRechazo;
  final DateTime? rechazadoEn;
  final DateTime? creadoEn;
  final DateTime? actualizadoEn;
  final DateTime? fechaOperacionRegistrada;

  bool get tieneFoto => fotoUrl != null && fotoUrl!.isNotEmpty;
  bool get estaDisponible => estado.estaDisponible;
  bool get esPendiente => estado.esPendiente;
  bool get estaVendida => estado.estaVendida;

  /// Fecha en la que la publicación dejó de estar disponible.
  ///
  /// Se usa la fecha informada por el backend para la operación y, si no
  /// viene, se cae a la fecha del cambio de estado correspondiente.
  DateTime? get fechaOperacion =>
      fechaOperacionRegistrada ?? vendidoEn ?? eliminadoEn ?? creadoEn;

  PublicacionMarketplace copyWith({bool? esFavorita}) {
    return PublicacionMarketplace(
      id: id,
      titulo: titulo,
      descripcion: descripcion,
      precio: precio,
      categoria: categoria,
      condicion: condicion,
      estado: estado,
      fotoUrl: fotoUrl,
      esMia: esMia,
      esFavorita: esFavorita ?? this.esFavorita,
      puedeEditar: puedeEditar,
      puedeEliminar: puedeEliminar,
      puedeRetirar: puedeRetirar,
      puedeMarcarVendida: puedeMarcarVendida,
      contactoDisponible: contactoDisponible,
      vendidoEn: vendidoEn,
      motivoEliminacion: motivoEliminacion,
      eliminadoPorRol: eliminadoPorRol,
      eliminadoEn: eliminadoEn,
      motivoRechazo: motivoRechazo,
      rechazadoEn: rechazadoEn,
      creadoEn: creadoEn,
      actualizadoEn: actualizadoEn,
      fechaOperacionRegistrada: fechaOperacionRegistrada,
    );
  }

  @override
  List<Object?> get props => [
    id,
    titulo,
    descripcion,
    precio,
    categoria,
    condicion,
    estado,
    fotoUrl,
    esMia,
    esFavorita,
    puedeEditar,
    puedeEliminar,
    puedeRetirar,
    puedeMarcarVendida,
    contactoDisponible,
    vendidoEn,
    motivoEliminacion,
    eliminadoPorRol,
    eliminadoEn,
    motivoRechazo,
    rechazadoEn,
    creadoEn,
    actualizadoEn,
    fechaOperacionRegistrada,
  ];
}
