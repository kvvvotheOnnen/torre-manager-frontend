enum EstadoVisita {
  autorizada,
  enCurso,
  finalizada,
  cancelada,
  vencida;

  static EstadoVisita desde(String valor) {
    return switch (valor) {
      'autorizada' => EstadoVisita.autorizada,
      'en_curso' => EstadoVisita.enCurso,
      'finalizada' => EstadoVisita.finalizada,
      'cancelada' => EstadoVisita.cancelada,
      'vencida' => EstadoVisita.vencida,
      _ => EstadoVisita.autorizada,
    };
  }

  String get etiqueta {
    return switch (this) {
      EstadoVisita.autorizada => 'Autorizada',
      EstadoVisita.enCurso => 'Dentro',
      EstadoVisita.finalizada => 'Finalizada',
      EstadoVisita.cancelada => 'Cancelada',
      EstadoVisita.vencida => 'Vencida',
    };
  }

  bool get estaActiva =>
      this == EstadoVisita.autorizada || this == EstadoVisita.enCurso;
}
