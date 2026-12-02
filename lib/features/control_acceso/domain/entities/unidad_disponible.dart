class UnidadDisponible {
  const UnidadDisponible({
    required this.id,
    required this.identificador,
    required this.agrupacion,
  });

  final String id;
  final String identificador;
  final String? agrupacion;

  String get etiqueta =>
      agrupacion == null || agrupacion!.isEmpty
          ? identificador
          : '$agrupacion · $identificador';
}
