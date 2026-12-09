/// Estado visual de un día del calendario de reservas.
enum EstadoDia {
  disponible,
  pendiente,
  ocupado,
  propio,
  pasado,
  bloqueado;

  static EstadoDia desde(String valor) {
    return switch (valor) {
      'pendiente' => EstadoDia.pendiente,
      'ocupado' => EstadoDia.ocupado,
      'propio' => EstadoDia.propio,
      'pasado' => EstadoDia.pasado,
      'bloqueado' => EstadoDia.bloqueado,
      _ => EstadoDia.disponible,
    };
  }

  String get etiqueta {
    return switch (this) {
      EstadoDia.disponible => 'Disponible',
      EstadoDia.pendiente => 'Pendiente de aprobación',
      EstadoDia.ocupado => 'Agendado por otro residente',
      EstadoDia.propio => 'Tu reserva',
      EstadoDia.pasado => 'No disponible',
      EstadoDia.bloqueado => 'No disponible',
    };
  }

  bool get reservado => this != EstadoDia.disponible;
}
