import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/funcion_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/widgets/navegacion_por_rol.dart';

const _funcionesConserje = [
  FuncionDashboard(
    id: 'paqueteria',
    titulo: 'Paquetería',
    descripcion: 'Encomiendas',
    icono: 'package',
    capacidades: ['paqueteria.ver'],
    ambito: AmbitoFuncion.proyecto,
    ruta: '/paqueteria',
  ),
  FuncionDashboard(
    id: 'solicitudes_residente',
    titulo: 'Gestión de residentes',
    descripcion: 'Solicitudes',
    icono: 'domain',
    capacidades: ['residentes.gestionar'],
    ambito: AmbitoFuncion.proyecto,
    ruta: '/admin/modulos/solicitudes_residente',
  ),
];

void main() {
  test('conserje conserva las funciones autorizadas en el sidebar', () {
    var panel = 0;
    FuncionDashboard? funcionAbierta;

    final secciones = construirSeccionesFunciones(
      funciones: _funcionesConserje,
      location: '/admin/modulos/solicitudes_residente',
      onPanel: () => panel++,
      onAbrir: (funcion) => funcionAbierta = funcion,
    );

    expect(secciones.map((seccion) => seccion.title), [
      'Navegación',
      'Comunidad',
    ]);
    expect(secciones.first.items.single.label, 'Panel');
    secciones.first.items.single.onTap();
    expect(panel, 1);

    final funciones = secciones.last;
    expect(funciones.items.map((item) => item.label), [
      'Paquetería',
      'Gestión de residentes',
    ]);
    expect(
      funciones.items
          .firstWhere((item) => item.label == 'Gestión de residentes')
          .selected,
      isTrue,
    );

    funciones.items.first.onTap();
    expect(funcionAbierta?.id, 'paqueteria');
  });
}
