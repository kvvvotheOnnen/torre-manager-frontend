import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/comunicado.dart';
import '../entities/tipo_comunicado.dart';
import '../repositories/comunicados_repository.dart';

class ListarNoticiasComunicadosUseCase {
  const ListarNoticiasComunicadosUseCase(this._repository);

  final ComunicadosRepositoryInterface _repository;

  Future<Either<Failure, List<Comunicado>>> call({
    CategoriaComunicado? categoria,
  }) => _repository.listarNoticias(categoria: categoria);
}
