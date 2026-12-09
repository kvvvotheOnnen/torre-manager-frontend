import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/acceso_dto.dart';
import '../models/configuracion_control_acceso_dto.dart';
import '../models/estacionamiento_dto.dart';
import '../models/unidad_con_ocupantes_dto.dart';
import '../models/unidad_disponible_dto.dart';
import '../models/visita_dto.dart';

class ControlAccesoRemoteDataSource {
  const ControlAccesoRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<VisitaDto>> listarMisVisitas() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.controlAccesoMisVisitasPath,
    );
    return _leerLista(response.data, 'visitas', VisitaDto.fromJson);
  }

  Future<VisitaDto> crearVisita({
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
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.controlAccesoMisVisitasPath,
      data: {
        'unidad_principal_id': unidadPrincipalId,
        'nombre_visitante': nombreVisitante,
        'documento': documento,
        'telefono': telefono,
        'cantidad_personas': cantidadPersonas,
        'fecha': _fecha(fecha),
        'hora_desde': horaDesde,
        'hora_hasta': horaHasta,
        'requiere_estacionamiento': requiereEstacionamiento,
        'patente': patente,
        'notas': notas,
      },
    );
    return _leerVisita(response.data);
  }

  Future<VisitaDto> cancelarVisita(String id) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.controlAccesoCancelarVisitaPath(id),
    );
    return _leerVisita(response.data);
  }

  Future<List<UnidadDisponibleDto>> listarMisUnidades() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.misUnidadesPath,
    );
    return _leerLista(
      response.data,
      'unidades',
      UnidadDisponibleDto.fromJson,
    );
  }

  Future<List<VisitaDto>> listarVisitasEsperadas() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.controlAccesoVisitasEsperadasPath,
    );
    return _leerLista(response.data, 'visitas', VisitaDto.fromJson);
  }

  Future<List<VisitaDto>> listarVisitasPasadas() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.controlAccesoVisitasPasadasPath,
    );
    return _leerLista(response.data, 'visitas', VisitaDto.fromJson);
  }

  Future<List<UnidadConOcupantesDto>> listarUnidades() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.controlAccesoUnidadesPath,
    );
    return _leerLista(
      response.data,
      'unidades',
      UnidadConOcupantesDto.fromJson,
    );
  }

  Future<List<AccesoDto>> listarBitacora({
    String? fecha,
    String? tipoPersona,
    bool? soloAbiertos,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.controlAccesoBitacoraPath,
      queryParameters: {
        'fecha': ?fecha,
        'tipo_persona': ?tipoPersona,
        if (soloAbiertos != null) 'solo_abiertos': soloAbiertos ? 1 : 0,
      },
    );
    return _leerLista(response.data, 'accesos', AccesoDto.fromJson);
  }

  Future<List<EstacionamientoDto>> listarEstacionamientos() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.controlAccesoEstacionamientosPath,
    );
    return _leerLista(
      response.data,
      'estacionamientos',
      EstacionamientoDto.fromJson,
    );
  }

  Future<AccesoDto> registrarAcceso({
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
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.controlAccesoAccesosPath,
      data: {
        'tipo_persona': tipoPersona,
        'visita_id': visitaId,
        'unidad_principal_id': unidadPrincipalId,
        'usuario_residente_id': usuarioResidenteId,
        'nombre': nombre,
        'documento': documento,
        'patente': patente,
        'usar_estacionamiento': usarEstacionamiento,
        'estacionamiento_id': estacionamientoId,
        'observaciones': observaciones,
      },
    );
    return _leerAcceso(response.data);
  }

  Future<AccesoDto> registrarSalida({
    required String id,
    required bool cerrarVehiculo,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.controlAccesoSalidaPath(id),
      data: {'cerrar_vehiculo': cerrarVehiculo},
    );
    final data = response.data;
    final salida = data?['salida'];
    if (salida is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return AccesoDto.fromJson(Map<String, dynamic>.from(salida));
  }

  Future<ConfiguracionControlAccesoDto> obtenerConfiguracion() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.controlAccesoConfiguracionPath,
    );
    final data = response.data;
    final configuracion = data?['configuracion'];
    if (configuracion is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return ConfiguracionControlAccesoDto.fromJson(
      Map<String, dynamic>.from(configuracion),
    );
  }

  Future<ConfiguracionControlAccesoDto> actualizarConfiguracion({
    required String horaLimite,
    required int minutosTolerancia,
  }) async {
    final response = await _client.put<Map<String, dynamic>>(
      AppConfig.controlAccesoConfiguracionPath,
      data: {
        'hora_limite': horaLimite,
        'minutos_tolerancia': minutosTolerancia,
      },
    );
    final data = response.data;
    final configuracion = data?['configuracion'];
    if (configuracion is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return ConfiguracionControlAccesoDto.fromJson(
      Map<String, dynamic>.from(configuracion),
    );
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

  VisitaDto _leerVisita(Map<String, dynamic>? data) {
    final visita = data?['visita'];
    if (visita is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return VisitaDto.fromJson(Map<String, dynamic>.from(visita));
  }

  AccesoDto _leerAcceso(Map<String, dynamic>? data) {
    final acceso = data?['acceso'];
    if (acceso is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return AccesoDto.fromJson(Map<String, dynamic>.from(acceso));
  }

  String _fecha(DateTime fecha) {
    final anio = fecha.year.toString().padLeft(4, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '$anio-$mes-$dia';
  }
}
