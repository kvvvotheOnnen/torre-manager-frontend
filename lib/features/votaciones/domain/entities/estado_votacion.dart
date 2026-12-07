enum EstadoVotacion {
  programada,
  activa,
  cerrada;

  static EstadoVotacion desde(String valor) {
    return switch (valor) {
      'programada' => EstadoVotacion.programada,
      'cerrada' => EstadoVotacion.cerrada,
      _ => EstadoVotacion.activa,
    };
  }

  bool get permiteVotar => this == EstadoVotacion.activa;

  bool get estaCerrada => this == EstadoVotacion.cerrada;

  String get etiqueta => switch (this) {
    EstadoVotacion.programada => 'Programada',
    EstadoVotacion.activa => 'Activa',
    EstadoVotacion.cerrada => 'Cerrada',
  };
}
