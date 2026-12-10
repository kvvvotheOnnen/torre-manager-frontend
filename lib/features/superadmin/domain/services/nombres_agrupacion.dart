/// Indica si [nombre] ya existe entre [nombresExistentes].
///
/// La comparación ignora espacios externos y mayúsculas/minúsculas. Los nombres
/// vacíos no se consideran duplicados: la obligatoriedad se valida aparte.
bool nombreAgrupacionDuplicado(
  String nombre,
  Iterable<String> nombresExistentes,
) {
  final normalizado = nombre.trim().toLowerCase();

  if (normalizado.isEmpty) return false;

  return nombresExistentes.any(
    (existente) => existente.trim().toLowerCase() == normalizado,
  );
}
