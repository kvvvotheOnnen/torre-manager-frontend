import '../../domain/entities/configuracion_gasto_comun.dart';
import 'resumen_alicuotas_dto.dart';
import 'tarifa_clasificacion_gasto_comun_dto.dart';

class ConfiguracionGastoComunDto {
  const ConfiguracionGastoComunDto({
    required this.proyectoId,
    required this.diaGeneracion,
    required this.tasaFondoReserva,
    required this.tasaInteresMora,
    required this.tarifaM3AguaCaliente,
    required this.configurada,
    required this.tarifas,
    required this.resumenAlicuotas,
    this.diaCorte = 27,
  });

  factory ConfiguracionGastoComunDto.fromJson(Map<String, dynamic> json) {
    final tarifas = (json['tarifas'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (item) => TarifaClasificacionGastoComunDto.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();

    final resumen = json['resumen_alicuotas'];

    return ConfiguracionGastoComunDto(
      proyectoId: '${json['proyecto_id'] ?? ''}',
      diaGeneracion: _entero(json['dia_generacion']),
      diaCorte: json['dia_corte'] == null ? 27 : _entero(json['dia_corte']),
      tasaFondoReserva: _decimal(json['tasa_fondo_reserva']),
      tasaInteresMora: _decimal(json['tasa_interes_mora']),
      tarifaM3AguaCaliente: _decimal(json['tarifa_m3_agua_caliente']),
      configurada: json['configurada'] == true,
      tarifas: tarifas,
      resumenAlicuotas: resumen is Map
          ? ResumenAlicuotasDto.fromJson(Map<String, dynamic>.from(resumen))
          : const ResumenAlicuotasDto(total: 0, valido: false),
    );
  }

  final String proyectoId;
  final int diaGeneracion;
  final double tasaFondoReserva;
  final double tasaInteresMora;
  final double tarifaM3AguaCaliente;
  final bool configurada;
  final List<TarifaClasificacionGastoComunDto> tarifas;
  final ResumenAlicuotasDto resumenAlicuotas;
  final int diaCorte;

  ConfiguracionGastoComun toEntity() {
    return ConfiguracionGastoComun(
      proyectoId: proyectoId,
      diaGeneracion: diaGeneracion,
      tasaFondoReserva: tasaFondoReserva,
      tasaInteresMora: tasaInteresMora,
      tarifaM3AguaCaliente: tarifaM3AguaCaliente,
      configurada: configurada,
      tarifas: tarifas.map((tarifa) => tarifa.toEntity()).toList(),
      resumenAlicuotas: resumenAlicuotas.toEntity(),
      diaCorte: diaCorte,
    );
  }
}

int _entero(dynamic valor) {
  if (valor is int) return valor;
  return int.tryParse('$valor') ?? 0;
}

double _decimal(dynamic valor) {
  if (valor is num) return valor.toDouble();
  return double.tryParse('$valor') ?? 0;
}
