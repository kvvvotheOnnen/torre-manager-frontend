import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/cambio_unidad_historial.dart';
import '../entities/ocupante_vinculado.dart';
import '../entities/residente_sin_unidad.dart';
import '../entities/unidad_con_ocupantes.dart';

abstract interface class CambioUnidadResidenteRepository {
  Future<Either<Failure, List<OcupanteVinculado>>> listarOcupantes();

  Future<Either<Failure, List<UnidadConOcupantes>>> listarUnidades();

  Future<Either<Failure, List<CambioUnidadHistorial>>> listarHistorial({
    String? tipo,
  });

  Future<Either<Failure, List<ResidenteSinUnidad>>> listarResidentesSinUnidad({
    required String email,
  });

  Future<Either<Failure, void>> anexar({
    required String usuarioId,
    required String unidadPrincipalId,
    required String tipoVinculo,
  });

  Future<Either<Failure, void>> mover({
    required String vinculoId,
    required String unidadPrincipalId,
  });

  Future<Either<Failure, void>> liberar({required String unidadPrincipalId});
}
