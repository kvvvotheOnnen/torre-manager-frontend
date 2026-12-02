/// Estado visual de un día del calendario de reservas.
enum EstadoDia {
  disponible,
  pendiente,
  ocupado,
  propio;

  static EstadoDia desde(String valor) {
    return switch (valor) {
      'pendiente' => EstadoDia.pendiente,
      'ocupado' => EstadoDia.ocupado,
      'propio' => EstadoDia.propio,
      _ => EstadoDia.disponible,
    };
  }

  String get etiqueta {
    return switch (this) {
      EstadoDia.disponible => 'Disponible',
      EstadoDia.pendiente => 'Pendiente de aprobación',
      EstadoDia.ocupado => 'Agendado por otro residente',
      EstadoDia.propio => 'Tu reserva',
    };
  }

  bool get reservado => this != EstadoDia.disponible;
}
