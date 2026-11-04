import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Fondo de cielo con sol, nubes y destellos, dibujado por código.
class BackgroundActivities extends StatelessWidget {
  const BackgroundActivities({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(
      child: CustomPaint(painter: _FondoPainter()),
    );
  }
}

/// Título dentro de un óvalo con borde de arcoíris y nubes en las esquinas.
class ArcoirisTitulo extends StatelessWidget {
  const ArcoirisTitulo({
    super.key,
    required this.texto,
    required this.alto,
    required this.tamanoTexto,
  });

  final String texto;
  final double alto;
  final double tamanoTexto;

  static const _bandas = [
    Color(0xFFFF4D4D),
    Color(0xFFFF9F1C),
    Color(0xFFFFE23D),
    Color(0xFF4CD964),
    Color(0xFF3AA0FF),
  ];

  @override
  Widget build(BuildContext context) {
    final grosor = alto * 0.04;
    final marco = grosor * _bandas.length;

    return SizedBox(
      height: alto,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _ArcoirisPainter(grosor)),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: marco + alto * 0.28,
                vertical: marco,
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    texto,
                    style: TextStyle(
                      fontSize: tamanoTexto,
                      fontWeight: FontWeight.w800,
                      color: AppColors.tituloNaranja,
                      shadows: const [
                        Shadow(
                          color: Colors.black45,
                          blurRadius: 3,
                          offset: Offset(1, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pintores
// ---------------------------------------------------------------------------

class _FondoPainter extends CustomPainter {
  const _FondoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // Cielo: celeste → lila.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5CC3FF), Color(0xFF8FA6FF), Color(0xFFC08BFF)],
        ).createShader(rect),
    );

    // Manchas suaves abajo: menta a la derecha, lila claro a la izquierda.
    canvas.drawCircle(
      Offset(w * 0.96, h * 1.08),
      h * 0.78,
      Paint()..color = const Color(0xBF7FE8C8),
    );
    canvas.drawCircle(
      Offset(w * 0.02, h * 1.02),
      h * 0.62,
      Paint()..color = const Color(0x99D8C2FF),
    );

    _sol(canvas, Offset(w * 0.19, h * 0.11), (h * 0.085).clamp(18.0, 46.0));
    _nube(canvas, Offset(w * 0.27, h * 0.17), w * 0.11, cara: true);
    _nube(canvas, Offset(w * 0.80, h * 0.15), w * 0.11, cara: true);
    _nube(canvas, Offset(w * 0.05, h * 0.99), w * 0.14);
    _nube(canvas, Offset(w * 0.62, h * 1.00), w * 0.12);

    _destello(canvas, Offset(w * 0.38, h * 0.07), 7);
    _destello(canvas, Offset(w * 0.69, h * 0.09), 6);
    _destello(canvas, Offset(w * 0.97, h * 0.42), 6);
  }

  @override
  bool shouldRepaint(covariant _FondoPainter old) => false;
}

class _ArcoirisPainter extends CustomPainter {
  const _ArcoirisPainter(this.grosor);

  final double grosor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const bandas = ArcoirisTitulo._bandas;

    // Bandas concéntricas, de afuera hacia adentro.
    for (var i = 0; i < bandas.length; i++) {
      final d = grosor * i + grosor / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.deflate(d),
          Radius.circular(size.height / 2 - d),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor + 0.6
          ..color = bandas[i],
      );
    }

    // Interior oscuro donde va el texto.
    final interior = rect.deflate(grosor * bandas.length);
    canvas.drawRRect(
      RRect.fromRectAndRadius(interior, Radius.circular(interior.height / 2)),
      Paint()..color = const Color(0xFF4F6D86),
    );

    // Nubes en las esquinas de abajo.
    final a = size.height;
    _nube(canvas, Offset(a * 0.22, a * 0.98), a * 0.5);
    _nube(canvas, Offset(size.width - a * 0.22, a * 0.98), a * 0.5);
  }

  @override
  bool shouldRepaint(covariant _ArcoirisPainter old) => old.grosor != grosor;
}

// ---------------------------------------------------------------------------
// Dibujos
// ---------------------------------------------------------------------------

void _sol(Canvas canvas, Offset c, double r) {
  final rayo = Paint()
    ..color = const Color(0xFFFFC21A)
    ..strokeWidth = r * 0.22
    ..strokeCap = StrokeCap.round;

  for (var i = 0; i < 10; i++) {
    final ang = i * math.pi / 5;
    final dir = Offset(math.cos(ang), math.sin(ang));
    canvas.drawLine(c + dir * (r * 1.25), c + dir * (r * 1.6), rayo);
  }
  canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFD93B));
  _cara(canvas, c, r);
}

void _nube(Canvas canvas, Offset c, double ancho, {bool cara = false}) {
  final sombra = Paint()..color = const Color(0x33356AA8);
  final blanco = Paint()..color = Colors.white;

  void forma(Paint p, Offset d) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c + d, width: ancho, height: ancho * 0.34),
        Radius.circular(ancho * 0.17),
      ),
      p,
    );
    canvas.drawCircle(c + d + Offset(-ancho * 0.20, -ancho * 0.10), ancho * 0.18, p);
    canvas.drawCircle(c + d + Offset(ancho * 0.02, -ancho * 0.20), ancho * 0.26, p);
    canvas.drawCircle(c + d + Offset(ancho * 0.26, -ancho * 0.08), ancho * 0.17, p);
  }

  forma(sombra, Offset(0, ancho * 0.04));
  forma(blanco, Offset.zero);
  if (cara) _cara(canvas, c + Offset(ancho * 0.02, -ancho * 0.16), ancho * 0.16);
}

/// Carita feliz: ojos, mejillas y sonrisa.
void _cara(Canvas canvas, Offset c, double r) {
  const tinta = Color(0xFF37474F);
  final ojo = Paint()..color = tinta;
  canvas.drawCircle(c + Offset(-r * 0.32, -r * 0.10), r * 0.09, ojo);
  canvas.drawCircle(c + Offset(r * 0.32, -r * 0.10), r * 0.09, ojo);

  final mejilla = Paint()..color = const Color(0x66FF6F91);
  canvas.drawCircle(c + Offset(-r * 0.52, r * 0.18), r * 0.13, mejilla);
  canvas.drawCircle(c + Offset(r * 0.52, r * 0.18), r * 0.13, mejilla);

  canvas.drawArc(
    Rect.fromCenter(
      center: c + Offset(0, r * 0.12),
      width: r * 0.5,
      height: r * 0.4,
    ),
    0.2,
    math.pi - 0.4,
    false,
    Paint()
      ..color = tinta
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.07
      ..strokeCap = StrokeCap.round,
  );
}

/// Destello de cuatro puntas.
void _destello(Canvas canvas, Offset c, double r) {
  final path = Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
    ..close();
  canvas.drawPath(path, Paint()..color = const Color(0xCCFFFFFF));
}