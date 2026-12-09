import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/widgets/charts/donut_chart.dart';
import 'package:torre_manager_frontend/core/widgets/charts/horizontal_bar_chart.dart';
import 'package:torre_manager_frontend/core/widgets/charts/line_chart.dart';

Widget _envolver(Widget child) {
  return MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('dona muestra segmentos y centro', (tester) async {
    await tester.pumpWidget(
      _envolver(
        const DonutChart(
          segmentos: [
            DonutSegmento(etiqueta: 'Pagadas', valor: 7, color: Colors.green),
            DonutSegmento(etiqueta: 'Pendientes', valor: 3, color: Colors.grey),
          ],
          centro: Text('70%'),
        ),
      ),
    );

    expect(find.text('70%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('línea muestra valores y etiquetas', (tester) async {
    await tester.pumpWidget(
      _envolver(
        const LineChart(
          puntos: [
            LineChartPoint(etiqueta: 'Nov', valor: 6000, valorTexto: r'$6k'),
            LineChartPoint(etiqueta: 'Dic', valor: 7000, valorTexto: r'$7k'),
          ],
        ),
      ),
    );

    expect(find.text(r'$6k'), findsOneWidget);
    expect(find.text(r'$7k'), findsOneWidget);
    expect(find.text('Nov'), findsOneWidget);
    expect(find.text('Dic'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('barras horizontales muestran etiquetas y valores', (
    tester,
  ) async {
    await tester.pumpWidget(
      _envolver(
        const HorizontalBarChart(
          barras: [
            BarraHorizontal(
              etiqueta: 'Reservas',
              valor: 3,
              valorTexto: '3',
              color: Colors.orange,
            ),
            BarraHorizontal(
              etiqueta: 'Paquetes',
              valor: 5,
              valorTexto: '5',
              color: Colors.blue,
            ),
          ],
        ),
      ),
    );

    expect(find.text('Reservas'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Paquetes'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
