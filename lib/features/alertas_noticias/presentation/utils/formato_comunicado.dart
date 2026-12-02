const List<String> _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

String fechaComunicado(DateTime? fecha) {
  if (fecha == null) return '';
  return '${fecha.day} ${_meses[fecha.month - 1]} ${fecha.year}';
}

String fechaHoraComunicado(DateTime? fecha) {
  if (fecha == null) return '';
  final hora = fecha.hour.toString().padLeft(2, '0');
  final minuto = fecha.minute.toString().padLeft(2, '0');
  return '${fechaComunicado(fecha)} · $hora:$minuto';
}

String haceCuantoComunicado(DateTime? fecha) {
  if (fecha == null) return '';
  final diferencia = DateTime.now().difference(fecha);
  if (diferencia.inMinutes < 1) return 'Ahora';
  if (diferencia.inMinutes < 60) {
    return 'Hace ${diferencia.inMinutes} min';
  }
  if (diferencia.inHours < 24) {
    return 'Hace ${diferencia.inHours} h';
  }
  if (diferencia.inDays == 1) return 'Ayer';
  if (diferencia.inDays < 7) {
    return 'Hace ${diferencia.inDays} días';
  }
  return fechaComunicado(fecha);
}
