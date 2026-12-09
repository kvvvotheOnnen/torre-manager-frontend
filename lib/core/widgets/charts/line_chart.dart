import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class LineChartPoint {
  const LineChartPoint({
    required this.etiqueta,
    required this.valor,
    this.clave,
    this.valorTexto,
    this.tooltip,
  });

  final String etiqueta;
  final double valor;
  final String? clave;
  final String? valorTexto;
  final String? tooltip;

  @override
  bool operator ==(Object other) {
    return other is LineChartPoint &&
        other.etiqueta == etiqueta &&
        other.valor == valor &&
        other.clave == clave &&
        other.valorTexto == valorTexto &&
        other.tooltip == tooltip;
  }

  @override
  int get hashCode => Object.hash(etiqueta, valor, clave, valorTexto, tooltip);
}

class LineChart extends StatelessWidget {
  const LineChart({
    super.key,
    required this.puntos,
    this.altura = 160,
    this.claveSeleccionada,
    this.colorLinea,
    this.colorAcento,
    this.mensajeVacio = 'Sin datos para mostrar.',
  });

  final List<LineChartPoint> puntos;
  final double altura;
  final String? claveSeleccionada;
  final Color? colorLinea;
  final Color? colorAcento;
  final String mensajeVacio;

  static const double _paddingTop = 24;
  static const double _paddingBottom = 22;
  static const double _paddingHorizontal = 8;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final linea = colorLinea ?? p.primary;
    final acento = colorAcento ?? p.accent;

    if (puntos.isEmpty) {
      return Center(
        child: Text(
          mensajeVacio,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: p.inkMuted),
        ),
      );
    }

    return SizedBox(
      height: altura,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final ancho = constraints.maxWidth;
          final anchoContenido = math.max(ancho, puntos.length * 72.0);
          final area = Rect.fromLTRB(
            _paddingHorizontal,
            _paddingTop,
            anchoContenido - _paddingHorizontal,
            altura - _paddingBottom,
          );
          final maximo = puntos.fold<double>(
            0,
            (actual, punto) => math.max(actual, punto.valor),
          );
          final divisor = maximo == 0 ? 1 : maximo;
          final posiciones = <Offset>[];

          for (var i = 0; i < puntos.length; i++) {
            final x = puntos.length == 1
                ? area.center.dx
                : area.left + (area.width * i / (puntos.length - 1));
            final y = area.bottom - (puntos[i].valor / divisor) * area.height;
            posiciones.add(Offset(x, y));
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: RepaintBoundary(
              child: SizedBox(
                width: anchoContenido,
                height: altura,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _LineChartPainter(
                          puntos: posiciones,
                          area: area,
                          lineColor: linea,
                          accentColor: acento,
                          gridColor: p.border,
                          fillStart: linea.withValues(alpha: 0.24),
                          fillEnd: linea.withValues(alpha: 0),
                          seleccionado: _indiceSeleccionado(),
                        ),
                      ),
                    ),
                    for (var i = 0; i < puntos.length; i++) ...[
                      Positioned(
                        left: (posiciones[i].dx - 40).clamp(
                          0.0,
                          anchoContenido - 80,
                        ),
                        top: (posiciones[i].dy - 20).clamp(0.0, altura - 24),
                        width: 80,
                        child: Text(
                          puntos[i].valorTexto ??
                              formatearValor(puntos[i].valor),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                      Positioned(
                        left: (posiciones[i].dx - 30).clamp(
                          0.0,
                          anchoContenido - 60,
                        ),
                        top: altura - _paddingBottom + 4,
                        width: 60,
                        child: Text(
                          puntos[i].etiqueta,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                      if (puntos[i].tooltip != null)
                        Positioned(
                          left: posiciones[i].dx - 16,
                          top: posiciones[i].dy - 16,
                          width: 32,
                          height: 32,
                          child: Tooltip(
                            message: puntos[i].tooltip!,
                            child: const SizedBox.expand(),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  int? _indiceSeleccionado() {
    if (claveSeleccionada == null) return null;
    for (var i = 0; i < puntos.length; i++) {
      if (puntos[i].clave == claveSeleccionada) return i;
    }
    return null;
  }
}

String formatearValor(double valor) {
  if (valor == valor.roundToDouble()) return valor.toInt().toString();
  return valor.toStringAsFixed(1);
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({
    required this.puntos,
    required this.area,
    required this.lineColor,
    required this.accentColor,
    required this.gridColor,
    required this.fillStart,
    required this.fillEnd,
    required this.seleccionado,
  });

  final List<Offset> puntos;
  final Rect area;
  final Color lineColor;
  final Color accentColor;
  final Color gridColor;
  final Color fillStart;
  final Color fillEnd;
  final int? seleccionado;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.55)
      ..strokeWidth = 1;

    for (var i = 0; i <= 3; i++) {
      final y = area.top + area.height * i / 3;
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), gridPaint);
    }

    final linea = _construirLinea();

    final areaPath = Path.from(linea)
      ..lineTo(puntos.last.dx, area.bottom)
      ..lineTo(puntos.first.dx, area.bottom)
      ..close();

    final relleno = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [fillStart, fillEnd],
      ).createShader(area);
    canvas.drawPath(areaPath, relleno);

    final lineaPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linea, lineaPaint);

    for (var i = 0; i < puntos.length; i++) {
      final esSeleccionado = seleccionado == i;
      if (esSeleccionado) {
        canvas.drawCircle(
          puntos[i],
          8,
          Paint()..color = accentColor.withValues(alpha: 0.22),
        );
      }
      canvas.drawCircle(
        puntos[i],
        esSeleccionado ? 5 : 4,
        Paint()..color = lineColor,
      );
      canvas.drawCircle(
        puntos[i],
        esSeleccionado ? 2.5 : 2,
        Paint()..color = Colors.white,
      );
    }
  }

  Path _construirLinea() {
    final path = Path();

    if (puntos.length == 1) {
      final y = puntos.first.dy;
      path
        ..moveTo(area.left, y)
        ..lineTo(area.right, y);
      return path;
    }

    path.moveTo(puntos.first.dx, puntos.first.dy);

    for (var i = 0; i < puntos.length - 1; i++) {
      final actual = puntos[i];
      final siguiente = puntos[i + 1];
      final medioX = (actual.dx + siguiente.dx) / 2;

      path.cubicTo(
        medioX,
        actual.dy,
        medioX,
        siguiente.dy,
        siguiente.dx,
        siguiente.dy,
      );
    }

    return path;
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.seleccionado != seleccionado ||
        oldDelegate.area != area ||
        !listEquals(oldDelegate.puntos, puntos);
  }
}
