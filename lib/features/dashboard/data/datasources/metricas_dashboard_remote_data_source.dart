import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/metricas_operativas_dashboard_dto.dart';
import '../models/resumen_dashboard_residente_dto.dart';

/// Única clase de la feature autorizada a usar `dio` para métricas.
class MetricasDashboardRemoteDataSource {
  const MetricasDashboardRemoteDataSource(this._client);

  final ApiClient _client;

  Future<MetricasOperativasDashboardDto> obtenerOperativas() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.dashboardMetricasPath,
    );

    return MetricasOperativasDashboardDto.fromJson(response.data ?? const {});
  }

  Future<ResumenDashboardResidenteDto> obtenerResumenResidente() async {
    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.dashboardResidentePath,
    );

    return ResumenDashboardResidenteDto.fromJson(response.data ?? const {});
  }
}
