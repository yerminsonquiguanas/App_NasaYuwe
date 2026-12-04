import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/months_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../models/months_model.dart';
import '../../widgets/module_header.dart' show mostrarDialogoSalir;
import '../../widgets/widgets_toys.dart';

const _cardBody = Color(0xFFFFFBF2);
const _meaningInk = Color(0xFF6B665B);
const _violet = Color(0xFF5B3FC4);
const _violetLight = Color(0xFF9A7CF0);
const _violetDark = Color(0xFF3A2590);
const _gold = Color(0xFFFFC928);

// Botones del encabezado (los mismos de los otros módulos).
const _btnGreen = Color(0xFF4CB043);
const _btnOrange = Color(0xFFF5922B);
const _btnRed = Color(0xFFE5484D);

Color _darker(Color c, [double t = 0.3]) => Color.lerp(c, Colors.black, t)!;
Color _lighter(Color c, [double t = 0.25]) => Color.lerp(c, Colors.white, t)!;

/// Contorno alrededor del texto para que se lea sobre cualquier color.
List<Shadow> _outline(Color c, [double d = 1.2]) => [
      Shadow(color: c, offset: Offset(-d, -d)),
      Shadow(color: c, offset: Offset(d, -d)),
      Shadow(color: c, offset: Offset(-d, d)),
      Shadow(color: c, offset: Offset(d, d)),
    ];

class MonthsView extends StatefulWidget {
  const MonthsView({super.key});

  @override
  State<MonthsView> createState() => _MonthsViewState();
}

class _MonthsViewState extends State<MonthsView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    // Las hojas aparecen una tras otra al abrir la pantalla.
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _confirmExit(MonthsController c) async {
    final exit = await mostrarDialogoSalir(context, c.model.common);
    if (exit) await c.closeApp();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<MonthsController>();

    return Scaffold(
      backgroundColor: const Color(0xFF7FD4F5),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundMonths,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const _FallbackBackground(),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final h = box.maxHeight;
                final w = box.maxWidth;
                final margin = (w * 0.02).clamp(8.0, 24.0);
                final button = (h * 0.13).clamp(40.0, 60.0);
                final titleSize = (h * 0.055).clamp(16.0, 30.0);
                final gap = (h * 0.02).clamp(4.0, 14.0);

                return Padding(
                  padding: EdgeInsets.all(margin),
                  child: Column(
                    children: [
                      _Header(
                        c: c,
                        button: button,
                        titleSize: titleSize,
                        onClose: () => _confirmExit(c),
                      ),
                      SizedBox(height: gap),
                      Expanded(child: _Stage(c: c, animation: _anim)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fondo de respaldo: cielo y confeti dibujados por código
// ---------------------------------------------------------------------------

class _FallbackBackground extends StatelessWidget {
  const _FallbackBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7FD4F5), Color(0xFFB8A8F0), Color(0xFFF7C6E0)],
        ),
      ),
      child: CustomPaint(painter: _ConfettiPainter(), size: Size.infinite),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter();

  static const _colors = [
    Color(0x66FFFFFF),
    Color(0x55FFD84D),
    Color(0x55FF8FB8),
    Color(0x5566E0C4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Posiciones fijas (sin azar): el fondo siempre se ve igual.
    for (var i = 0; i < 36; i++) {
      final x = ((i * 37) % 100) / 100 * size.width;
      final y = ((i * 53 + 11) % 100) / 100 * size.height;
      final r = 4.0 + (i % 4) * 3;
      canvas.drawCircle(Offset(x, y), r, Paint()..color = _colors[i % 4]);
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => false;
}

// ---------------------------------------------------------------------------
// Encabezado: botones, letrero de calendario y frase de ayuda
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({
    required this.c,
    required this.button,
    required this.titleSize,
    required this.onClose,
  });

  final MonthsController c;
  final double button;
  final double titleSize;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final model = c.model;
    final gap = button * 0.2;
    // Ambos lados miden lo mismo, así el título queda centrado de verdad.
    final side = button * 2 + gap;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: side,
          child: Row(
            children: [
              BotonCuadrado(
                icono: Icons.arrow_back_rounded,
                color: _btnGreen,
                etiqueta: model.backLabel,
                size: button,
                onTap: () => c.back(context),
              ),
              SizedBox(width: gap),
              BotonCuadrado(
                icono: Icons.home_rounded,
                color: _btnOrange,
                etiqueta: model.homeLabel,
                size: button,
                onTap: () => c.goHome(context),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _CalendarSign(text: model.title, fontSize: titleSize),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _HintPill(text: model.hint),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: side,
          child: Align(
            alignment: Alignment.topRight,
            child: BotonCuadrado(
              icono: Icons.close_rounded,
              color: _btnRed,
              etiqueta: model.closeLabel,
              size: button,
              onTap: onClose,
            ),
          ),
        ),
      ],
    );
  }
}

/// Anilla metálica de carpeta.
class _Ring extends StatelessWidget {
  const _Ring(this.size);

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 0.55,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Color(0xFF9AA0A6)],
        ),
        borderRadius: BorderRadius.circular(size),
        border: Border.all(color: const Color(0xFF5F6368), width: 1.5),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 2)),
        ],
      ),
    );
  }
}

/// Letrero morado con anillas arriba y estrellitas, como una hoja de calendario.
class _CalendarSign extends StatelessWidget {
  const _CalendarSign({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final ring = fontSize * 0.7;
    final star = fontSize * 0.9;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: EdgeInsets.only(top: ring * 0.4),
          padding: EdgeInsets.symmetric(
            horizontal: fontSize * 1.8,
            vertical: fontSize * 0.28,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_violetLight, _violet],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(color: _violetDark, offset: Offset(0, 4)),
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: _outline(_violetDark, 1.6),
            ),
          ),
        ),
        Positioned(top: 0, left: fontSize * 1.0, child: _Ring(ring)),
        Positioned(top: 0, right: fontSize * 1.0, child: _Ring(ring)),
        Positioned(
          left: -star * 0.4,
          bottom: -star * 0.3,
          child: Icon(Icons.star_rounded, size: star, color: _gold),
        ),
        Positioned(
          right: -star * 0.4,
          bottom: -star * 0.3,
          child: Icon(Icons.star_rounded, size: star, color: _gold),
        ),
      ],
    );
  }
}

class _HintPill extends StatelessWidget {
  const _HintPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(215),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.touch_app_rounded, size: 16, color: _violet),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF4527A0),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escenario: una fila de hojas por semestre
// ---------------------------------------------------------------------------

class _Stage extends StatelessWidget {
  const _Stage({required this.c, required this.animation});

  final MonthsController c;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final model = c.model;

    Widget cardOf(Month m) => Aparece(
          animacion: animation,
          inicio: math.min(0.55, (m.number - 1) * 0.045),
          child: _MonthCard(
            month: m,
            selected: m.number == c.selectedNumber,
            onTap: () => c.select(m),
          ),
        );

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final gap = (w * 0.012).clamp(6.0, 14.0);

        // Horizontal: todo cabe en pantalla, una fila por semestre.
        if (w >= 700) {
          final ribbonH = (h * 0.075).clamp(24.0, 34.0);
          final cols = model.semesters.first.months.length;
          final cardW = (w - gap * (cols - 1)) / cols;
          // En pantallas grandes las hojas no se estiran a lo alto.
          final maxCardH = cardW * 1.25;

          return Column(
            children: [
              for (var s = 0; s < model.semesters.length; s++) ...[
                if (s > 0) SizedBox(height: gap * 1.5),
                _Ribbon(
                  text: model.semesters[s].title,
                  color: model.semesters[s].color,
                  height: ribbonH,
                ),
                SizedBox(height: gap + 6),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxCardH),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0;
                              i < model.semesters[s].months.length;
                              i++) ...[
                            if (i > 0) SizedBox(width: gap),
                            Expanded(
                              child: cardOf(model.semesters[s].months[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        }

        // Pantalla angosta: 2 o 3 columnas y desplazamiento vertical.
        final cols = w >= 420 ? 3 : 2;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              for (final s in model.semesters) ...[
                _Ribbon(text: s.title, color: s.color, height: 30),
                const SizedBox(height: 6),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 10),
                  crossAxisCount: cols,
                  mainAxisSpacing: gap * 1.5,
                  crossAxisSpacing: gap,
                  childAspectRatio: 1.0,
                  children: [for (final m in s.months) cardOf(m)],
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Cinta de color con el título del semestre.
class _Ribbon extends StatelessWidget {
  const _Ribbon({
    required this.text,
    required this.color,
    required this.height,
  });

  final String text;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: height * 0.5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_lighter(color, 0.2), color],
          ),
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: [
            BoxShadow(color: _darker(color, 0.35), offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_rounded, color: Colors.white, size: height * 0.55),
            SizedBox(width: height * 0.2),
            Text(
              text,
              style: TextStyle(
                fontSize: height * 0.5,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                shadows: _outline(_darker(color, 0.45), 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hoja de calendario de un mes
// ---------------------------------------------------------------------------

class _MonthCard extends StatelessWidget {
  const _MonthCard({
    required this.month,
    required this.selected,
    required this.onTap,
  });

  final Month month;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = month.color;

    return Semantics(
      button: true,
      selected: selected,
      label: '${month.meaning}, ${month.word}',
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.07 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final h = box.maxHeight;
              // Todo se mide con la dimensión más pequeña de la hoja.
              final u = math.min(w, h);
              final radius = u * 0.14;
              final bandH = h * 0.36;
              final ring = (u * 0.15).clamp(12.0, 24.0);
              final badge = (u * 0.2).clamp(16.0, 28.0);

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        color: _cardBody,
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(
                          color: selected ? _gold : Colors.white,
                          width: selected ? 4 : 3,
                        ),
                        boxShadow: [
                          if (selected)
                            BoxShadow(
                              color: color.withAlpha(200),
                              blurRadius: 18,
                              spreadRadius: 2,
                            )
                          else
                            const BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(0, 4),
                            ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(radius - 2),
                        child: Column(
                          children: [
                            // Banda de color con el número.
                            Container(
                              height: bandH,
                              width: double.infinity,
                              alignment: Alignment.center,
                              padding: EdgeInsets.only(top: ring * 0.3),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [_lighter(color, 0.18), color],
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${month.number}',
                                  style: TextStyle(
                                    fontSize: bandH * 0.7,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    shadows: _outline(_darker(color, 0.45), 1.4),
                                  ),
                                ),
                              ),
                            ),
                            // Nombres: el conjunto se encoge si no cabe.
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: u * 0.07,
                                  vertical: u * 0.04,
                                ),
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          month.word,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: (u * 0.2).clamp(12.0, 26.0),
                                            fontWeight: FontWeight.w900,
                                            color: _darker(color, 0.35),
                                          ),
                                        ),
                                        SizedBox(height: u * 0.03),
                                        Text(
                                          month.meaning,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: (u * 0.13).clamp(10.0, 17.0),
                                            fontStyle: FontStyle.italic,
                                            fontWeight: FontWeight.w700,
                                            color: _meaningInk,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Anillas de carpeta, sobre el borde de arriba.
                  Positioned(
                    top: -ring * 0.4,
                    left: w * 0.26 - ring * 0.275,
                    child: _Ring(ring),
                  ),
                  Positioned(
                    top: -ring * 0.4,
                    right: w * 0.26 - ring * 0.275,
                    child: _Ring(ring),
                  ),

                  // Altavoz: indica cuál mes se está escuchando.
                  if (selected)
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        width: badge,
                        height: badge,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          Icons.volume_up_rounded,
                          color: Colors.white,
                          size: badge * 0.62,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}