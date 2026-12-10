import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/boleta_gasto_comun_dto.dart';
import '../models/cambio_gasto_comun_dto.dart';
import '../models/configuracion_gasto_comun_dto.dart';
import '../models/metricas_gasto_comun_dto.dart';
import '../models/estado_cuenta_gasto_comun_dto.dart';
import '../models/multa_unidad_dto.dart';
import '../models/pago_gasto_comun_dto.dart';
import '../models/pago_iniciado_gasto_comun_dto.dart';
import '../models/periodo_gasto_comun_dto.dart';
import '../models/unidad_multa_dto.dart';

class GastosComunesRemoteDataSource {
  const GastosComunesRemoteDataSource(this._client);

  final ApiClient _client;

  Future<ConfiguracionGastoComunDto> obtenerConfiguracion() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.gastosComunesConfiguracionPath,
    );
    return _leerConfiguracion(response.data);
  }

  Future<ConfiguracionGastoComunDto> guardarConfiguracion({
    required int diaGeneracion,
    int diaCorte = 27,
    required double tasaFondoReserva,
    required double tasaInteresMora,
    required double tarifaM3AguaCaliente,
    required List<({String? clasificacionId, double alicuota})> tarifas,
  }) async {
    final response = await _client.put<Map<String, dynamic>>(
      AppConfig.gastosComunesConfiguracionPath,
      data: {
        'dia_generacion': diaGeneracion,
        'dia_corte': diaCorte,
        'tasa_fondo_reserva': tasaFondoReserva,
        'tasa_interes_mora': tasaInteresMora,
        'tarifa_m3_agua_caliente': tarifaM3AguaCaliente,
        'tarifas': tarifas
            .map(
              (tarifa) => {
                'clasificacion_id': tarifa.clasificacionId,
                'alicuota': tarifa.alicuota,
              },
            )
            .toList(),
      },
    );
    return _leerConfiguracion(response.data);
  }

  Future<PeriodoGastoComunDto> obtenerPeriodo(String periodo) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.gastosComunesPeriodoPath(periodo),
    );
    return _leerPeriodo(response.data);
  }

  Future<PeriodoGastoComunDto> guardarPeriodo(
    String periodo, {
    required int totalGastosOrdinarios,
    required int totalGastosExtraordinarios,
  }) async {
    final response = await _client.put<Map<String, dynamic>>(
      AppConfig.gastosComunesPeriodoPath(periodo),
      data: {
        'total_gastos_ordinarios': totalGastosOrdinarios,
        'total_gastos_extraordinarios': totalGastosExtraordinarios,
      },
    );
    return _leerPeriodo(response.data);
  }

  Future<PeriodoGastoComunDto> generarPeriodo(String periodo) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.gastosComunesGenerarPath(periodo),
    );
    return _leerPeriodo(response.data);
  }

  Future<List<CambioGastoComunDto>> listarHistorial() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.gastosComunesHistorialPath,
    );

    final items = response.data?['cambios'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map(
          (item) =>
              CambioGastoComunDto.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<EstadoCuentaGastoComunDto> obtenerEstadoCuenta() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.gastosComunesEstadoCuentaPath,
    );

    return EstadoCuentaGastoComunDto.fromJson(response.data ?? const {});
  }

  Future<PagoIniciadoGastoComunDto> iniciarPago(
    String boletaId, {
    bool incluirMultas = false,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.gastosComunesPagarPath(boletaId),
      data: {'incluir_multas': incluirMultas},
    );

    return PagoIniciadoGastoComunDto.fromJson(response.data ?? const {});
  }

  Future<List<PagoGastoComunDto>> listarPagosAdmin({
    String? periodo,
    String? estado,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.gastosComunesPagosAdminPath,
      queryParameters: {
        if (periodo != null && periodo.isNotEmpty) 'periodo': periodo,
        if (estado != null && estado.isNotEmpty) 'estado': estado,
      },
    );

    final items = response.data?['pagos'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map(
          (item) => PagoGastoComunDto.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<MetricasGastoComunDto> obtenerMetricas({String? periodo}) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.gastosComunesMetricasPath,
      queryParameters: {
        if (periodo != null && periodo.isNotEmpty) 'periodo': periodo,
      },
    );

    return MetricasGastoComunDto.fromJson(response.data ?? const {});
  }

  Future<List<BoletaGastoComunDto>> listarBoletas() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.gastosComunesBoletasPath,
    );

    final items = response.data?['boletas'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map(
          (item) =>
              BoletaGastoComunDto.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<List<UnidadMultaDto>> listarUnidadesMulta({String? busqueda}) async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.gastosComunesUnidadesMultaPath,
      queryParameters: {
        if (busqueda != null && busqueda.isNotEmpty) 'busqueda': busqueda,
      },
    );

    final items = response.data?['unidades'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map((item) => UnidadMultaDto.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<MultaUnidadDto>> listarMultas() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.gastosComunesMultasPath,
    );

    return _leerMultas(response.data);
  }

  Future<List<MultaUnidadDto>> listarHistorialMultas() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.gastosComunesHistorialMultasPath,
    );

    return _leerMultas(response.data);
  }

  Future<MultaUnidadDto> crearMulta({
    required String unidadPrincipalId,
    required int monto,
    required String motivo,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.gastosComunesMultasPath,
      data: {
        'unidad_principal_id': unidadPrincipalId,
        'monto': monto,
        'motivo': motivo,
      },
    );

    final multa = response.data?['multa'];
    if (multa is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }

    return MultaUnidadDto.fromJson(Map<String, dynamic>.from(multa));
  }

  Future<void> eliminarMulta(String multaId) async {
    await _client.delete<Map<String, dynamic>>(
      AppConfig.gastosComunesMultaPath(multaId),
    );
  }

  List<MultaUnidadDto> _leerMultas(Map<String, dynamic>? data) {
    final items = data?['multas'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map((item) => MultaUnidadDto.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  ConfiguracionGastoComunDto _leerConfiguracion(Map<String, dynamic>? data) {
    final configuracion = data?['configuracion'];
    if (configuracion is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return ConfiguracionGastoComunDto.fromJson(
      Map<String, dynamic>.from(configuracion),
    );
  }

  PeriodoGastoComunDto _leerPeriodo(Map<String, dynamic>? data) {
    final periodo = data?['periodo'];
    if (periodo is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return PeriodoGastoComunDto.fromJson(Map<String, dynamic>.from(periodo));
  }
}
