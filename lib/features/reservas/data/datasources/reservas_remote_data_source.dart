import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/bloqueo_reserva_dto.dart';
import '../models/espacio_reservable_dto.dart';
import '../models/pago_reserva_iniciado_dto.dart';
import '../models/reserva_dto.dart';

class ReservasRemoteDataSource {
  const ReservasRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<EspacioReservableDto>> listarEspacios() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.reservasEspaciosPath,
    );
    return _leerLista(
      response.data,
      'espacios',
      EspacioReservableDto.fromJson,
    );
  }

  Future<EspacioReservableDto> actualizarPrecioReferencia({
    required String espacioId,
    required int precioReferencia,
  }) async {
    final response = await _client.put<Map<String, dynamic>>(
      AppConfig.reservaPrecioReferenciaPath(espacioId),
      data: {'precio_referencia': precioReferencia},
    );
    return _leerEspacio(response.data);
  }

  Future<CalendarioEspacioDto> obtenerCalendario({
    required String espacioId,
    required int anio,
    required int mes,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.reservasCalendarioPath(espacioId),
      queryParameters: {'anio': anio, 'mes': mes},
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return CalendarioEspacioDto.fromJson(data);
  }

  Future<List<UnidadReservableDto>> listarUnidades() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.reservasMisUnidadesPath,
    );
    return _leerLista(
      response.data,
      'unidades',
      UnidadReservableDto.fromJson,
    );
  }

  Future<TerminosReservaDto> obtenerTerminos() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.reservasTerminosPath,
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return TerminosReservaDto.fromJson(data);
  }

  Future<List<ReservaDto>> listarMisReservas() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.reservasMisReservasPath,
    );
    return _leerLista(response.data, 'reservas', ReservaDto.fromJson);
  }

  Future<List<ReservaDto>> listarReservas({String? estado}) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.reservasBasePath,
      queryParameters: {'estado': ?estado},
    );
    return _leerLista(response.data, 'reservas', ReservaDto.fromJson);
  }

  Future<ReservaDto> crear({
    required String instalacionExtraId,
    required String unidadPrincipalId,
    required DateTime fecha,
    required int cantidadPersonas,
    required String motivo,
    required String nombreResponsable,
    required bool aceptaTerminos,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.reservasBasePath,
      data: {
        'instalacion_extra_id': instalacionExtraId,
        'unidad_principal_id': unidadPrincipalId,
        'fecha': _fecha(fecha),
        'cantidad_personas': cantidadPersonas,
        'motivo': motivo,
        'nombre_responsable': nombreResponsable,
        'acepta_terminos': aceptaTerminos ? 1 : 0,
      },
    );
    return _leerReserva(response.data);
  }

  Future<ReservaDto> aprobar(String id, {required int monto}) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.reservaAprobarPath(id),
      data: {'monto': monto},
    );
    return _leerReserva(response.data);
  }

  Future<List<BloqueoReservaDto>> listarBloqueos({
    String? espacioId,
    bool? activo,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.reservasBloqueosPath,
      queryParameters: {
        'espacio_id': ?espacioId,
        'activo': ?activo,
      },
    );
    return _leerLista(response.data, 'bloqueos', BloqueoReservaDto.fromJson);
  }

  Future<BloqueoReservaDto> bloquearDia({
    required String espacioId,
    required DateTime fecha,
    required String motivo,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.reservasBloqueosPath,
      data: {
        'instalacion_extra_id': espacioId,
        'fecha': _fecha(fecha),
        'motivo': motivo,
      },
    );
    return _leerBloqueo(response.data);
  }

  Future<BloqueoReservaDto> desbloquearDia(String id) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.reservaDesbloquearPath(id),
    );
    return _leerBloqueo(response.data);
  }

  Future<PagoReservaIniciadoDto> iniciarPago(String id) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.reservaPagarPath(id),
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return PagoReservaIniciadoDto.fromJson(data);
  }

  Future<ReservaDto> rechazar({
    required String id,
    required String motivo,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.reservaRechazarPath(id),
      data: {'motivo': motivo},
    );
    return _leerReserva(response.data);
  }

  Future<ReservaDto> cancelar(String id) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.reservaCancelarPath(id),
    );
    return _leerReserva(response.data);
  }

  List<T> _leerLista<T>(
    Map<String, dynamic>? data,
    String clave,
    T Function(Map<String, dynamic>) desdeJson,
  ) {
    final items = data?[clave] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map((item) => desdeJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  ReservaDto _leerReserva(Map<String, dynamic>? data) {
    final reserva = data?['reserva'];
    if (reserva is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return ReservaDto.fromJson(Map<String, dynamic>.from(reserva));
  }

  BloqueoReservaDto _leerBloqueo(Map<String, dynamic>? data) {
    final bloqueo = data?['bloqueo'];
    if (bloqueo is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return BloqueoReservaDto.fromJson(Map<String, dynamic>.from(bloqueo));
  }

  EspacioReservableDto _leerEspacio(Map<String, dynamic>? data) {
    final espacio = data?['espacio'];
    if (espacio is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return EspacioReservableDto.fromJson(Map<String, dynamic>.from(espacio));
  }

  String _fecha(DateTime fecha) {
    final anio = fecha.year.toString().padLeft(4, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '$anio-$mes-$dia';
  }
}
