import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/adjunto_comunicado.dart';
import '../entities/comunicado.dart';
import '../entities/tipo_comunicado.dart';

abstract class ComunicadosRepositoryInterface {
  Future<Either<Failure, List<Comunicado>>> listarAlertas();

  Future<Either<Failure, List<Comunicado>>> listarNoticias({
    CategoriaComunicado? categoria,
  });

  Future<Either<Failure, List<Comunicado>>> listarHistorial();

  Future<Either<Failure, Comunicado>> crear({
    required TipoComunicado tipo,
    required String titulo,
    required String mensaje,
    required CategoriaComunicado categoria,
    required DestinatariosComunicado destinatarios,
    AdjuntoComunicado? adjunto,
  });

  Future<Either<Failure, Comunicado>> resolver(String id);

  Future<Either<Failure, void>> eliminar(String id);
}
