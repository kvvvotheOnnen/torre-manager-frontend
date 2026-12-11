import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_cambio_unidad.dart';

abstract interface class HistorialCambioUnidadRepository {
  Future<Either<Failure, List<HistorialCambioUnidadGuardado>>> listar({
    TipoHistorialCambioUnidad? tipo,
  });

  Future<Either<Failure, HistorialCambioUnidadGuardado>> recuperar(
    TipoHistorialCambioUnidad tipo,
    String clave,
  );

  Future<Either<Failure, List<int>>> descargar(
    TipoHistorialCambioUnidad tipo,
    String clave,
  );

  Future<Either<Failure, List<int>>> vistaPrevia();
}
