import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/administrador.dart';
import '../entities/clasificacion_unidad.dart';
import '../entities/definicion_agrupacion.dart';
import '../entities/instalacion_extra.dart';
import '../entities/modulo_general.dart';
import '../entities/modulo_sistema.dart';
import '../entities/nuevo_administrador.dart';
import '../entities/proyecto_detalle.dart';
import '../entities/resumen_proyecto.dart';
import '../entities/tipo_condominio.dart';

abstract interface class SuperadminRepositoryInterface {
  Future<Either<Failure, List<ResumenProyecto>>> listarProyectos();

  Future<Either<Failure, List<Administrador>>> listarAdministradores();

  Future<Either<Failure, Administrador>> crearAdministrador({
    required String nombre,
    required String correo,
    required String password,
    List<String>? proyectoIds,
  });

  Future<Either<Failure, ProyectoDetalle>> crearProyecto({
    required String nombre,
    String? descripcion,
    required TipoCondominio tipoCondominio,
    required List<ModuloSistema> modulos,
    required List<DefinicionAgrupacion> agrupaciones,
    required List<InstalacionExtra> instalaciones,
    required List<String> adminIds,
    int estacionamientos = 0,
    int bodegas = 0,
  });

  Future<Either<Failure, ProyectoDetalle>> obtenerProyecto(String id);

  Future<Either<Failure, ProyectoDetalle>> iniciarProyectoBorrador({
    required String nombre,
    String? descripcion,
  });

  Future<Either<Failure, ProyectoDetalle>> guardarPasoProyecto({
    required String id,
    required String nombre,
    String? descripcion,
    TipoCondominio? tipoCondominio,
    List<DefinicionAgrupacion>? agrupaciones,
    List<ClasificacionUnidad>? clasificaciones,
    List<InstalacionExtra>? instalaciones,
    List<ModuloSistema>? modulos,
    List<ModuloGeneral>? modulosDeshabilitados,
    List<String>? adminIds,
    List<NuevoAdministrador>? administradoresNuevos,
    bool resetEstructura = false,
    bool finalizar = false,
  });

  Future<Either<Failure, void>> descartarProyectoBorrador(String id);

  Future<Either<Failure, ProyectoDetalle>> actualizarProyecto({
    required String id,
    required String nombre,
    String? descripcion,
    required List<ModuloSistema> modulos,
    required List<ModuloGeneral> modulosDeshabilitados,
    required List<InstalacionExtra> instalaciones,
    required List<String> adminIds,
  });

  Future<Either<Failure, void>> eliminarProyecto(String id);

  Future<Either<Failure, List<ProyectoDetalle>>> listarMisProyectos();
}
