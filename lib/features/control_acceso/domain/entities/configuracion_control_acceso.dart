class ConfiguracionControlAcceso {
  const ConfiguracionControlAcceso({
    required this.horaLimiteEstacionamientoVisita,
    required this.minutosTolerancia,
    required this.zonaHoraria,
  });

  final String horaLimiteEstacionamientoVisita;
  final int minutosTolerancia;
  final String zonaHoraria;
}
