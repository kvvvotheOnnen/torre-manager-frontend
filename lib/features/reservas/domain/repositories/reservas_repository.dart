import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/bloqueo_reserva.dart';
import '../entities/espacio_reservable.dart';
import '../entities/pago_reserva_iniciado.dart';
import '../entities/reserva.dart';

abstract interface class ReservasRepositoryInterface {
  Future<Either<Failure, List<EspacioReservable>>> listarEspacios();

  Future<Either<Failure, EspacioReservable>> actualizarPrecioReferencia({
    required String espacioId,
    required int precioReferencia,
  });

  Future<Either<Failure, CalendarioEspacio>> obtenerCalendario({
    required String espacioId,
    required int anio,
    required int mes,
  });

  Future<Either<Failure, List<UnidadReservable>>> listarUnidades();

  Future<Either<Failure, TerminosReserva>> obtenerTerminos();

  Future<Either<Failure, List<Reserva>>> listarMisReservas();

  Future<Either<Failure, List<Reserva>>> listarReservas({String? estado});

  Future<Either<Failure, Reserva>> crearReserva({
    required String instalacionExtraId,
    required String unidadPrincipalId,
    required DateTime fecha,
    required int cantidadPersonas,
    required String motivo,
    required String nombreResponsable,
    required bool aceptaTerminos,
  });

  Future<Either<Failure, Reserva>> aprobarReserva(String id, {required int monto});

  Future<Either<Failure, Reserva>> rechazarReserva({
    required String id,
    required String motivo,
  });

  Future<Either<Failure, Reserva>> cancelarReserva(String id);

  Future<Either<Failure, PagoReservaIniciado>> iniciarPagoReserva(String id);

  Future<Either<Failure, List<BloqueoReserva>>> listarBloqueos({
    String? espacioId,
    bool? activo,
  });

  Future<Either<Failure, BloqueoReserva>> bloquearDia({
    required String espacioId,
    required DateTime fecha,
    required String motivo,
  });

  Future<Either<Failure, BloqueoReserva>> desbloquearDia(String id);
}
