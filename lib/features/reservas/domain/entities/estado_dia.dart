/// Estado visual de un día del calendario de reservas.
enum EstadoDia {
  disponible,
  pendiente,
  ocupado,
  propio,
  pasado;

  static EstadoDia desde(String valor) {
    return switch (valor) {
      'pendiente' => EstadoDia.pendiente,
      'ocupado' => EstadoDia.ocupado,
      'propio' => EstadoDia.propio,
      'pasado' => EstadoDia.pasado,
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
    };
  }

  bool get reservado => this != EstadoDia.disponible;
}
