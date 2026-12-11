import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/reportes_repository.dart';

/// Vista previa en PDF del historial de gasto común de una unidad.
/// El servidor la genera al pedirla y no la guarda.
class GenerarHistorialGastoComunUnidadUseCase {
  const GenerarHistorialGastoComunUnidadUseCase(this._repository);

  /// Tope del historial: los últimos 36 meses, contando el actual.
  static const int maximoMeses = 36;

  final ReportesRepository _repository;

  /// [desde] y [hasta] identifican meses; el día se ignora.
  Future<Either<Failure, List<int>>> execute({
    required String unidadId,
    required DateTime desde,
    required DateTime hasta,
    required DateTime hoy,
  }) async {
    final error = validar(desde: desde, hasta: hasta, hoy: hoy);
    if (error != null) {
      return Left(ValidationFailure(error));
    }

    return _repository.historialGastoComunUnidad(
      unidadId,
      desde: periodoDe(desde),
      hasta: periodoDe(hasta),
    );
  }

  /// Mensaje del problema del rango, o null si es válido.
  static String? validar({
    required DateTime desde,
    required DateTime hasta,
    required DateTime hoy,
  }) {
    final inicio = _indice(desde);
    final fin = _indice(hasta);
    final actual = _indice(hoy);

    if (inicio > fin) {
      return 'El mes de inicio no puede ser posterior al mes de término.';
    }
    if (fin > actual) {
      return 'El mes de término aún no comienza.';
    }
    if (inicio < actual - (maximoMeses - 1)) {
      return 'El historial abarca como máximo los últimos $maximoMeses meses.';
    }
    return null;
  }

  /// Primer día del mes que está [meses] meses antes del de [fecha].
  static DateTime mesesAtras(DateTime fecha, int meses) =>
      DateTime(fecha.year, fecha.month - meses);

  static String periodoDe(DateTime mes) =>
      '${mes.year}-${mes.month.toString().padLeft(2, '0')}';

  static int _indice(DateTime mes) => mes.year * 12 + mes.month - 1;
}
