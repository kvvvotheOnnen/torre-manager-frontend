import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:torre_manager_frontend/core/router/app_router.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/widgets/refrescar_al_volver_al_panel.dart';

void main() {
  late int vueltas;
  late GoRouter router;

  setUp(() {
    vueltas = 0;
    router = GoRouter(
      initialLocation: AppRoutes.dashboard,
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, _) => RefrescarAlVolverAlPanel(
            onVolver: () => vueltas++,
            child: const Text('Panel'),
          ),
        ),
        GoRoute(path: '/modulo', builder: (_, _) => const Text('Modulo')),
      ],
    );
  });

  tearDown(() => router.dispose());

  Future<void> montar(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  testWidgets('no avisa mientras se queda en el panel', (tester) async {
    await montar(tester);
    expect(find.text('Panel'), findsOneWidget);
    expect(vueltas, 0);
  });

  testWidgets('avisa una vez al volver con pop desde un push', (tester) async {
    await montar(tester);

    router.push('/modulo');
    await tester.pumpAndSettle();
    expect(find.text('Modulo'), findsOneWidget);
    expect(vueltas, 0);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Panel'), findsOneWidget);
    expect(vueltas, 1);
  });

  testWidgets('avisa al volver con go desde un push', (tester) async {
    await montar(tester);

    router.push('/modulo');
    await tester.pumpAndSettle();
    router.go(AppRoutes.dashboard);
    await tester.pumpAndSettle();

    expect(find.text('Panel'), findsOneWidget);
    expect(vueltas, 1);
  });

  testWidgets('avisa en cada vuelta', (tester) async {
    await montar(tester);

    for (var i = 0; i < 2; i++) {
      router.push('/modulo');
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
    }

    expect(vueltas, 2);
  });
}
