enum TipoComunicado {
  noticia('noticia', 'Noticia'),
  alerta('alerta', 'Alerta urgente');

  const TipoComunicado(this.valor, this.etiqueta);

  final String valor;
  final String etiqueta;

  bool get esAlerta => this == TipoComunicado.alerta;

  static TipoComunicado desde(String? valor) {
    return TipoComunicado.values.firstWhere(
      (tipo) => tipo.valor == valor,
      orElse: () => TipoComunicado.noticia,
    );
  }
}

enum CategoriaComunicado {
  comunidad('comunidad', 'Comunidad'),
  mantenimiento('mantenimiento', 'Mantenimiento'),
  seguridad('seguridad', 'Seguridad');

  const CategoriaComunicado(this.valor, this.etiqueta);

  final String valor;
  final String etiqueta;

  static CategoriaComunicado desde(String? valor) {
    return CategoriaComunicado.values.firstWhere(
      (categoria) => categoria.valor == valor,
      orElse: () => CategoriaComunicado.comunidad,
    );
  }
}

enum DestinatariosComunicado {
  todaLaComunidad('toda_la_comunidad', 'Toda la comunidad'),
  propietarios('propietarios', 'Solo propietarios'),
  residentes('residentes', 'Solo residentes');

  const DestinatariosComunicado(this.valor, this.etiqueta);

  final String valor;
  final String etiqueta;

  static DestinatariosComunicado desde(String? valor) {
    return DestinatariosComunicado.values.firstWhere(
      (destinatarios) => destinatarios.valor == valor,
      orElse: () => DestinatariosComunicado.todaLaComunidad,
    );
  }
}

enum EstadoComunicado {
  publicada('publicada', 'Publicada'),
  activa('activa', 'Activa'),
  resuelta('resuelta', 'Resuelta');

  const EstadoComunicado(this.valor, this.etiqueta);

  final String valor;
  final String etiqueta;

  static EstadoComunicado desde(String? valor) {
    return EstadoComunicado.values.firstWhere(
      (estado) => estado.valor == valor,
      orElse: () => EstadoComunicado.publicada,
    );
  }
}
