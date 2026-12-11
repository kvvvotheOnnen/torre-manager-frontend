import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/reservas/presentation/widgets/reservas_secciones_sidebar.dart';

void main() {
  test('administrador con todos los permisos ve todas las secciones', () {
    final secciones = construirSeccionesInstalacionesExtra(
      activa: SeccionInstalacionesExtra.bloqueos,
      puedeGestionar: true,
      puedeConfigurarPrecio: true,
      puedeBloquearDias: true,
      onSeleccionar: (_) {},
    );

    final items = secciones.single.items;
    expect(items.map((item) => item.label), [
      'Solicitudes',
      'Historial',
      'Precios',
      'Bloqueos',
      'Historial de bloqueos',
    ]);
    expect(
      items.firstWhere((item) => item.label == 'Bloqueos').selected,
      isTrue,
    );
  });

  test('conserje ve bloqueos e historial, pero no precios', () {
    final secciones = construirSeccionesInstalacionesExtra(
      activa: SeccionInstalacionesExtra.solicitudes,
      puedeGestionar: true,
      puedeConfigurarPrecio: false,
      puedeBloquearDias: true,
      onSeleccionar: (_) {},
    );

    final labels = secciones.single.items.map((item) => item.label).toList();
    expect(labels, [
      'Solicitudes',
      'Historial',
      'Bloqueos',
      'Historial de bloqueos',
    ]);
    expect(labels, isNot(contains('Precios')));
  });

  test('sin permiso de gestión no se construye la sección', () {
    final secciones = construirSeccionesInstalacionesExtra(
      activa: null,
      puedeGestionar: false,
      puedeConfigurarPrecio: false,
      puedeBloquearDias: false,
      onSeleccionar: (_) {},
    );

    expect(secciones, isEmpty);
  });

  test('Reportes PDF solo aparece con el permiso de historial', () {
    List<String> etiquetas({required bool reportesPdf}) =>
        construirSeccionesInstalacionesExtra(
          activa: SeccionInstalacionesExtra.reportesPdf,
          puedeGestionar: true,
          puedeConfigurarPrecio: false,
          puedeBloquearDias: true,
          puedeVerReportesPdf: reportesPdf,
          onSeleccionar: (_) {},
        ).single.items.map((item) => item.label).toList();

    expect(etiquetas(reportesPdf: true).last, 'Reportes PDF');
    expect(etiquetas(reportesPdf: false), isNot(contains('Reportes PDF')));
  });
}
