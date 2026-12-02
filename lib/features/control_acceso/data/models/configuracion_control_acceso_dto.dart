import '../../domain/entities/configuracion_control_acceso.dart';
import 'control_acceso_dto_utils.dart';

class ConfiguracionControlAccesoDto {
  const ConfiguracionControlAccesoDto({
    required this.horaLimiteEstacionamientoVisita,
    required this.minutosTolerancia,
    required this.zonaHoraria,
  });

  factory ConfiguracionControlAccesoDto.fromJson(Map<String, dynamic> json) {
    return ConfiguracionControlAccesoDto(
      horaLimiteEstacionamientoVisita: texto(
        json['hora_limite_estacionamiento_visita'],
      ),
      minutosTolerancia: entero(json['minutos_tolerancia']),
      zonaHoraria: texto(json['zona_horaria']),
    );
  }

  final String horaLimiteEstacionamientoVisita;
  final int minutosTolerancia;
  final String zonaHoraria;

  ConfiguracionControlAcceso toEntity() {
    return ConfiguracionControlAcceso(
      horaLimiteEstacionamientoVisita: horaLimiteEstacionamientoVisita,
      minutosTolerancia: minutosTolerancia,
      zonaHoraria: zonaHoraria,
    );
  }
}
