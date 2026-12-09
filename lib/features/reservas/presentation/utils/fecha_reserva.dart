const mesesReserva = <String>[
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

const diasSemanaReserva = <String>['L', 'M', 'M', 'J', 'V', 'S', 'D'];

String nombreMesReserva(int mes) {
  if (mes < 1 || mes > 12) return '';
  return mesesReserva[mes - 1];
}

int diasDelMes(int anio, int mes) => DateTime(anio, mes + 1, 0).day;

/// Cantidad de celdas vacías antes del día 1 (semana empieza en lunes).
int espaciosAntesDelMes(int anio, int mes) {
  final diaSemana = DateTime(anio, mes, 1).weekday;
  return diaSemana - 1;
}

String fechaCortaReserva(DateTime fecha) {
  final dia = fecha.day.toString().padLeft(2, '0');
  return '$dia ${nombreMesReserva(fecha.month).toLowerCase()} ${fecha.year}';
}

String fechaLargaReserva(DateTime fecha) {
  final dia = fecha.day.toString().padLeft(2, '0');
  return '$dia de ${nombreMesReserva(fecha.month).toLowerCase()} de ${fecha.year}';
}

String fechaCortaHoraReserva(DateTime fecha) {
  final dia = fecha.day.toString().padLeft(2, '0');
  final hora = fecha.hour.toString().padLeft(2, '0');
  final minuto = fecha.minute.toString().padLeft(2, '0');
  return '$dia/${fecha.month}/${fecha.year} $hora:$minuto';
}

String fechaApi(DateTime fecha) {
  final anio = fecha.year.toString().padLeft(4, '0');
  final mes = fecha.month.toString().padLeft(2, '0');
  final dia = fecha.day.toString().padLeft(2, '0');
  return '$anio-$mes-$dia';
}
