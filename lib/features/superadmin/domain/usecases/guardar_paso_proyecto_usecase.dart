import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/clasificacion_unidad.dart';
import '../entities/definicion_agrupacion.dart';
import '../entities/instalacion_extra.dart';
import '../entities/modulo_general.dart';
import '../entities/modulo_sistema.dart';
import '../entities/nuevo_administrador.dart';
import '../entities/proyecto_detalle.dart';
import '../entities/tipo_condominio.dart';
import '../repositories/superadmin_repository.dart';

class GuardarPasoProyectoUseCase {
  const GuardarPasoProyectoUseCase(this._repository);

  final SuperadminRepositoryInterface _repository;

  Future<Either<Failure, ProyectoDetalle>> call({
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
  }) {
    final nombreTrim = nombre.trim();

    if (nombreTrim.isEmpty) {
      return Future.value(
        Left(ValidationFailure('El nombre del proyecto es obligatorio.')),
      );
    }

    if (finalizar && (modulos == null || modulos.isEmpty)) {
      return Future.value(
        Left(ValidationFailure('Debes habilitar al menos un módulo.')),
      );
    }

    final totalAdministradores =
        (adminIds?.length ?? 0) + (administradoresNuevos?.length ?? 0);

    if (finalizar && totalAdministradores < 1) {
      return Future.value(
        Left(ValidationFailure('Debes asignar al menos un administrador.')),
      );
    }

    if (finalizar && totalAdministradores > 8) {
      return Future.value(
        Left(
          ValidationFailure(
            'El proyecto no puede tener más de 8 administradores.',
          ),
        ),
      );
    }

    if (!finalizar &&
        administradoresNuevos != null &&
        administradoresNuevos.isNotEmpty) {
      return Future.value(
        Left(
          ValidationFailure(
            'Los administradores nuevos solo se crean al finalizar el proyecto.',
          ),
        ),
      );
    }

    return _repository.guardarPasoProyecto(
      id: id,
      nombre: nombreTrim,
      descripcion: descripcion?.trim(),
      tipoCondominio: tipoCondominio,
      agrupaciones: agrupaciones,
      clasificaciones: clasificaciones,
      instalaciones: instalaciones,
      modulos: modulos,
      modulosDeshabilitados: modulosDeshabilitados,
      adminIds: adminIds,
      administradoresNuevos: administradoresNuevos,
      resetEstructura: resetEstructura,
      finalizar: finalizar,
    );
  }
}
