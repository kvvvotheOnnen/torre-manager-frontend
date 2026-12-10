import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../registro_residente/domain/entities/registro_residente.dart';
import '../entities/solicitud_unidad.dart';

abstract interface class SolicitarUnidadRepository {
  Future<Either<Failure, List<ProyectoRegistro>>> listarProyectos();

  /// Solo unidades disponibles para el tipo de vínculo indicado.
  Future<Either<Failure, List<UnidadRegistro>>> listarUnidadesDisponibles(
    String proyectoId,
    TipoVinculoRegistro tipo,
  );

  /// Devuelve el mensaje de confirmación del servidor.
  Future<Either<Failure, String>> solicitar(SolicitudUnidad solicitud);
}
