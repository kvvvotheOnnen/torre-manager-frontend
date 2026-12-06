import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/empleado_dto.dart';
import '../models/empleado_historial_dto.dart';

class EmpleadosRemoteDataSource {
  const EmpleadosRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<EmpleadoDto>> listar() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.empleadosPath,
    );

    final items = response.data?['empleados'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map((item) => EmpleadoDto.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<EmpleadoHistorialDto>> listarHistorial() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.empleadosHistorialPath,
    );

    final items = response.data?['historial'] as List<dynamic>? ?? const [];
    return items
        .whereType<Map>()
        .map(
          (item) =>
              EmpleadoHistorialDto.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<EmpleadoDto> crear({
    required String nombreCompleto,
    required String ocupacion,
    required String rut,
    required String telefono,
    required String telefonoEmergencia,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      AppConfig.empleadosPath,
      data: {
        'nombre_completo': nombreCompleto,
        'ocupacion': ocupacion,
        'rut': rut,
        'telefono': telefono,
        'telefono_emergencia': telefonoEmergencia,
      },
    );

    return _leerEmpleado(response.data);
  }

  Future<EmpleadoDto> actualizarSueldo({
    required String id,
    required int sueldoBruto,
  }) async {
    final response = await _client.patch<Map<String, dynamic>>(
      AppConfig.empleadoSueldoPath(id),
      data: {'sueldo_bruto': sueldoBruto},
    );

    return _leerEmpleado(response.data);
  }

  Future<void> eliminar(String id) async {
    await _client.delete<void>(AppConfig.empleadoPath(id));
  }

  EmpleadoDto _leerEmpleado(Map<String, dynamic>? data) {
    final item = data?['empleado'];
    if (item is! Map) {
      throw const FormatException('Respuesta sin empleado.');
    }
    return EmpleadoDto.fromJson(Map<String, dynamic>.from(item));
  }
}
