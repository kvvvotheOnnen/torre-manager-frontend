import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/entities/estado_votacion.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/entities/opcion_votacion.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/entities/resultado_votacion.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/entities/votacion.dart';
import 'package:torre_manager_frontend/features/votaciones/presentation/widgets/votacion_card.dart';

const _opciones = [
  OpcionVotacion(id: '1', etiqueta: 'Apruebo', orden: 1),
  OpcionVotacion(id: '2', etiqueta: 'Rechazo', orden: 2),
];

Votacion _votacion({
  EstadoVotacion estado = EstadoVotacion.activa,
  bool puedeVotar = true,
  bool yaVoto = false,
  String? miOpcionId,
  List<ResultadoVotacion>? resultados,
  int totalVotos = 0,
}) {
  return Votacion(
    id: '1',
    titulo: 'Cambio de proveedor de gas',
    descripcion: 'Decidir si cambiamos de proveedor.',
    fechaInicio: DateTime(2026, 12, 7),
    fechaFin: DateTime(2026, 12, 14),
    estado: estado,
    opciones: _opciones,
    totalVotos: totalVotos,
    puedeVotar: puedeVotar,
    yaVoto: yaVoto,
    miOpcionId: miOpcionId,
    resultados: resultados,
    creadoEn: DateTime(2026, 12, 7),
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.dark(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('muestra las opciones y notifica el voto', (tester) async {
    String? opcionElegida;

    await tester.pumpWidget(
      _wrap(
        VotacionCard(
          votacion: _votacion(),
          onVotar: (opcionId) => opcionElegida = opcionId,
        ),
      ),
    );

    expect(find.text('Apruebo'), findsOneWidget);
    expect(find.text('Rechazo'), findsOneWidget);

    await tester.tap(find.text('Apruebo'));
    await tester.pump();

    expect(opcionElegida, '1');
  });

  testWidgets('avisa que solo los propietarios pueden votar', (tester) async {
    await tester.pumpWidget(
      _wrap(
        VotacionCard(votacion: _votacion(puedeVotar: false), onVotar: (_) {}),
      ),
    );

    expect(
      find.text('Solo los propietarios pueden votar en esta votación.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'Apruebo'), findsNothing);
  });

  testWidgets('muestra el voto emitido por el usuario', (tester) async {
    await tester.pumpWidget(
      _wrap(
        VotacionCard(
          votacion: _votacion(
            puedeVotar: false,
            yaVoto: true,
            miOpcionId: '1',
            totalVotos: 1,
          ),
          onVotar: (_) {},
        ),
      ),
    );

    expect(find.text('Tu voto: Apruebo'), findsOneWidget);
  });

  testWidgets('muestra los resultados cuando están disponibles', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        VotacionCard(
          votacion: _votacion(
            estado: EstadoVotacion.cerrada,
            puedeVotar: false,
            totalVotos: 4,
            resultados: const [
              ResultadoVotacion(
                opcionId: '1',
                etiqueta: 'Apruebo',
                votos: 3,
                porcentaje: 75,
              ),
              ResultadoVotacion(
                opcionId: '2',
                etiqueta: 'Rechazo',
                votos: 1,
                porcentaje: 25,
              ),
            ],
          ),
          onVotar: (_) {},
        ),
      ),
    );

    expect(find.textContaining('75.0%'), findsOneWidget);
    expect(find.textContaining('25.0%'), findsOneWidget);
    expect(find.text('4 votos emitidos'), findsOneWidget);
  });
}
