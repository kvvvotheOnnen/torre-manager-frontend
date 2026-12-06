import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/router/app_router.dart';
import 'package:torre_manager_frontend/core/widgets/app_shell.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/modulo_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/widgets/admin_secciones.dart';

const _paqueteria = ModuloDashboard(
  id: 'paqueteria',
  nombre: 'Paquetería',
  descripcion: 'Encomiendas',
  tipo: TipoModuloDashboard.general,
  habilitado: true,
);

const _instalaciones = ModuloDashboard(
  id: 'instalaciones_extra',
  nombre: 'Instalaciones extra',
  descripcion: 'Reserva de instalaciones',
  tipo: TipoModuloDashboard.general,
  habilitado: true,
);

const _marketplace = ModuloDashboard(
  id: 'marketplace',
  nombre: 'Marketplace',
  descripcion: 'Compra y venta',
  tipo: TipoModuloDashboard.general,
  habilitado: true,
);

const _proyecto = ModuloDashboard(
  id: 'modulo_proyecto',
  nombre: 'Módulo del proyecto',
  descripcion: 'Configuración del proyecto',
  tipo: TipoModuloDashboard.proyecto,
  habilitado: true,
);

const _bloqueado = ModuloDashboard(
  id: 'modulo_bloqueado',
  nombre: 'Módulo bloqueado',
  descripcion: 'No habilitado',
  tipo: TipoModuloDashboard.general,
  habilitado: false,
);

void main() {
  test('construye las secciones y separa gestión de reservas', () {
    var panel = 0;
    var gestion = 0;
    ModuloDashboard? moduloAbierto;

    final secciones = construirSeccionesAdmin(
      modulos: const [_paqueteria, _instalaciones, _marketplace, _proyecto],
      location: AppRoutes.dashboard,
      onModulo: (modulo) => moduloAbierto = modulo,
      onPanel: () => panel++,
      onGestionReservas: () => gestion++,
    );

    expect(secciones.map((seccion) => seccion.title), [
      'Navegación',
      'Módulos del proyecto',
      'Módulos generales',
    ]);

    final navegacion = secciones[0];
    expect(navegacion.items.single.label, 'Panel');
    expect(navegacion.items.single.selected, isTrue);

    final proyecto = secciones[1];
    expect(proyecto.items.single.label, 'Módulo del proyecto');

    final generales = secciones[2];
    expect(generales.items.map((item) => item.label), [
      'Paquetería',
      'Instalaciones extra',
      'Gestión de reservas',
      'Marketplace',
    ]);

    expect(generales.items[2].selected, isFalse);
    generales.items[2].onTap();
    expect(gestion, 1);

    generales.items.first.onTap();
    expect(moduloAbierto?.id, 'paqueteria');
    navegacion.items.single.onTap();
    expect(panel, 1);
  });

  test('marca la sección activa según la ruta y conserva extras', () {
    final secciones = construirSeccionesAdmin(
      modulos: const [_paqueteria, _instalaciones, _bloqueado],
      location: AppRoutes.reservas,
      onModulo: (_) {},
      onPanel: () {},
      onGestionReservas: () {},
      extras: const [
        AppNavSection(
          title: 'Gastos comunes',
          subtitle: 'Administración',
          items: [
            AppNavItem(
              label: 'Métricas',
              icon: Icons.analytics_outlined,
              onTap: _sinAccion,
            ),
          ],
        ),
      ],
    );

    final generales = secciones.firstWhere(
      (seccion) => seccion.title == 'Módulos generales',
    );
    expect(
      generales.items
          .firstWhere((item) => item.label == 'Gestión de reservas')
          .selected,
      isTrue,
    );
    expect(
      generales.items
          .firstWhere((item) => item.label == 'Módulo bloqueado')
          .enabled,
      isFalse,
    );
    expect(secciones.last.title, 'Gastos comunes');
  });

  test('agrega gestión de reservas aunque no exista instalaciones extra', () {
    final secciones = construirSeccionesAdmin(
      modulos: const [_paqueteria],
      location: AppRoutes.reservas,
      onModulo: (_) {},
      onPanel: () {},
      onGestionReservas: () {},
    );

    expect(secciones.length, 2);
    expect(secciones[1].items.map((item) => item.label), [
      'Paquetería',
      'Gestión de reservas',
    ]);
    expect(secciones[1].items.last.selected, isTrue);
  });

  test('mapea las rutas administrativas', () {
    expect(rutaAdminModulo(_paqueteria), AppRoutes.paqueteriaGestion);
    expect(
      rutaAdminModulo(_instalaciones),
      AppRoutes.adminModulo('instalaciones_extra'),
    );
    expect(rutaAdminModulo(_marketplace), AppRoutes.adminModulo('marketplace'));
    expect(
      rutaAdminModulo(_proyecto),
      AppRoutes.adminModulo('modulo_proyecto'),
    );
  });
}

void _sinAccion() {}
