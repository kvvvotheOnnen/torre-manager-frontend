import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/acceso.dart';
import '../entities/configuracion_control_acceso.dart';
import '../entities/estacionamiento.dart';
import '../entities/unidad_con_ocupantes.dart';
import '../entities/unidad_disponible.dart';
import '../entities/visita.dart';

abstract interface class ControlAccesoRepositoryInterface {
  Future<Either<Failure, List<Visita>>> listarMisVisitas();

  Future<Either<Failure, Visita>> crearVisita({
    required String unidadPrincipalId,
    required String nombreVisitante,
    String? documento,
    String? telefono,
    required int cantidadPersonas,
    required DateTime fecha,
    required String horaDesde,
    required String horaHasta,
    required bool requiereEstacionamiento,
    String? patente,
    String? notas,
  });

  Future<Either<Failure, Visita>> cancelarVisita(String id);

  Future<Either<Failure, List<UnidadDisponible>>> listarMisUnidades();

  Future<Either<Failure, List<Visita>>> listarVisitasEsperadas();

  Future<Either<Failure, List<Visita>>> listarVisitasPasadas();

  Future<Either<Failure, List<UnidadConOcupantes>>> listarUnidades();

  Future<Either<Failure, List<Acceso>>> listarBitacora({
    String? fecha,
    String? tipoPersona,
    bool? soloAbiertos,
  });

  Future<Either<Failure, List<Estacionamiento>>> listarEstacionamientos();

  Future<Either<Failure, Acceso>> registrarAcceso({
    required String tipoPersona,
    String? visitaId,
    String? unidadPrincipalId,
    String? usuarioResidenteId,
    required String nombre,
    String? documento,
    String? patente,
    required bool usarEstacionamiento,
    String? estacionamientoId,
    String? observaciones,
  });

  Future<Either<Failure, Acceso>> registrarSalida({
    required String id,
    required bool cerrarVehiculo,
  });

  Future<Either<Failure, ConfiguracionControlAcceso>> obtenerConfiguracion();

  Future<Either<Failure, ConfiguracionControlAcceso>> actualizarConfiguracion({
    required String horaLimite,
    required int minutosTolerancia,
  });
}
