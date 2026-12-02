import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/adjunto_comunicado.dart';
import '../entities/comunicado.dart';
import '../entities/tipo_comunicado.dart';
import '../repositories/comunicados_repository.dart';

class CrearComunicadoUseCase {
  const CrearComunicadoUseCase(this._repository);

  final ComunicadosRepositoryInterface _repository;

  Future<Either<Failure, Comunicado>> call({
    required TipoComunicado tipo,
    required String titulo,
    required String mensaje,
    required CategoriaComunicado categoria,
    required DestinatariosComunicado destinatarios,
    AdjuntoComunicado? adjunto,
  }) => _repository.crear(
    tipo: tipo,
    titulo: titulo,
    mensaje: mensaje,
    categoria: categoria,
    destinatarios: destinatarios,
    adjunto: adjunto,
  );
}
