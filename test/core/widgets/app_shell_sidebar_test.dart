import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/core/widgets/app_shell.dart';
import 'package:torre_manager_frontend/core/widgets/sidebar_collapse_state.dart';

List<AppNavSection> _secciones() {
  return [
    AppNavSection(
      title: 'Navegación',
      items: [
        AppNavItem(
          label: 'Panel',
          icon: Icons.space_dashboard_outlined,
          onTap: () {},
        ),
      ],
    ),
    AppNavSection(
      title: 'Módulos del proyecto',
      items: [
        AppNavItem(
          label: 'Módulo A',
          icon: Icons.widgets_outlined,
          onTap: () {},
        ),
        AppNavItem(
          label: 'Módulo B',
          icon: Icons.widgets_outlined,
          onTap: () {},
        ),
      ],
    ),
    AppNavSection(
      title: 'Gastos comunes',
      subtitle: 'Administración del gasto común',
      items: [
        AppNavItem(label: 'Multas', icon: Icons.gavel_rounded, onTap: () {}),
      ],
    ),
  ];
}

Future<void> _montar(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: AppShell(
        sections: _secciones(),
        topBar: const SizedBox.shrink(),
        body: const SizedBox.expand(),
        userName: 'Test',
        roleLabel: 'administrador',
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void _configurarVista(WidgetTester tester, {required double width}) {
  tester.view.physicalSize = Size(width, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(SidebarCollapseState.reset);
  tearDown(SidebarCollapseState.reset);

  testWidgets('colapsa una sección sin afectar a las demás', (tester) async {
    _configurarVista(tester, width: 1400);
    await _montar(tester);

    expect(find.text('MÓDULOS DEL PROYECTO'), findsOneWidget);
    expect(find.text('Módulo A'), findsOneWidget);
    expect(find.text('Módulo B'), findsOneWidget);
    expect(find.text('Panel'), findsOneWidget);
    expect(find.text('Multas'), findsOneWidget);

    await tester.tap(find.text('MÓDULOS DEL PROYECTO'));
    await tester.pumpAndSettle();

    expect(find.text('Módulo A'), findsNothing);
    expect(find.text('Módulo B'), findsNothing);
    expect(find.text('Panel'), findsOneWidget);
    expect(find.text('Multas'), findsOneWidget);

    await tester.tap(find.text('MÓDULOS DEL PROYECTO'));
    await tester.pumpAndSettle();

    expect(find.text('Módulo A'), findsOneWidget);
    expect(find.text('Módulo B'), findsOneWidget);
  });

  testWidgets('mantiene el estado al reconstruir el sidebar', (tester) async {
    _configurarVista(tester, width: 1400);
    await _montar(tester);

    await tester.tap(find.text('MÓDULOS DEL PROYECTO'));
    await tester.pumpAndSettle();
    expect(find.text('Módulo A'), findsNothing);

    await _montar(tester);

    expect(find.text('Módulo A'), findsNothing);
    expect(find.text('Multas'), findsOneWidget);
  });

  testWidgets('permite colapsar secciones en el drawer móvil', (tester) async {
    _configurarVista(tester, width: 500);
    await _montar(tester);

    final scaffold = tester.state<ScaffoldState>(find.byType(Scaffold));
    scaffold.openDrawer();
    await tester.pumpAndSettle();

    expect(find.text('Módulo A'), findsOneWidget);

    await tester.tap(find.text('MÓDULOS DEL PROYECTO'));
    await tester.pumpAndSettle();

    expect(find.text('Módulo A'), findsNothing);
    expect(find.text('Multas'), findsOneWidget);
  });
}
