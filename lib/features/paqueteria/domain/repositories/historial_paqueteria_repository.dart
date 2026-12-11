import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_paqueteria.dart';

abstract interface class HistorialPaqueteriaRepository {
  Future<Either<Failure, List<HistorialPaqueteriaGuardado>>> listar({
    TipoHistorialPaqueteria? tipo,
  });

  Future<Either<Failure, HistorialPaqueteriaGuardado>> recuperar(
    TipoHistorialPaqueteria tipo,
    String clave,
  );

  Future<Either<Failure, List<int>>> descargar(
    TipoHistorialPaqueteria tipo,
    String clave,
  );

  Future<Either<Failure, List<int>>> vistaPrevia();
}
