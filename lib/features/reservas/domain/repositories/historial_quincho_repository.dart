import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/historial_quincho.dart';

abstract interface class HistorialQuinchoRepository {
  Future<Either<Failure, List<HistorialQuinchoGuardado>>> listar({
    TipoHistorialQuincho? tipo,
  });

  Future<Either<Failure, HistorialQuinchoGuardado>> recuperar(
    TipoHistorialQuincho tipo,
    String clave,
  );

  Future<Either<Failure, List<int>>> descargar(
    TipoHistorialQuincho tipo,
    String clave,
  );

  Future<Either<Failure, List<int>>> vistaPrevia();
}
