import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/times_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../models/times_model.dart';
import '../../widgets/module_header.dart' show mostrarDialogoSalir;
import '../../widgets/widgets_toys.dart';

const _skyDark = Color(0xFF14558A);
const _skyMid = Color(0xFF1F7FC4);
const _skyLight = Color(0xFF52C3F0);
const _gold = Color(0xFFFFD84D);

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

/// Destello de cuatro puntas.
void _drawSparkle(Canvas canvas, Offset c, double r, Paint paint) {
  final path = Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
    ..close();
  canvas.drawPath(path, paint);
}

class TimesView extends StatefulWidget {
  const TimesView({super.key});

  @override
  State<TimesView> createState() => _TimesViewState();
}

class _TimesViewState extends State<TimesView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    // Las fichas aparecen una tras otra al abrir y al cambiar de pestaña.
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _confirmExit(TimesController c) async {
    final exit = await mostrarDialogoSalir(context, c.model.common);
    if (exit) await c.closeApp();
  }

  void _selectGroup(TimesController c, int index) {
    if (index == c.groupIndex) return;
    c.selectGroup(index);
    _anim.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TimesController>();

    return Scaffold(
      backgroundColor: const Color(0xFF8ED8F8),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundTimes,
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
                final gap = (h * 0.015).clamp(4.0, 12.0);

                return Padding(
                  padding: EdgeInsets.all(margin),
                  child: Column(
                    children: [
                      _Header(
                        c: c,
                        button: button,
                        titleSize: titleSize,
                        onTab: (i) => _selectGroup(c, i),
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
// Fondo de respaldo: del amanecer a la noche, dibujado por código
// ---------------------------------------------------------------------------

class _FallbackBackground extends StatelessWidget {
  const _FallbackBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFFFE3A8), Color(0xFF8ED8F8), Color(0xFF8D7BE0)],
        ),
      ),
      child: CustomPaint(painter: _SkyPainter(), size: Size.infinite),
    );
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Resplandor del sol (izquierda) y de la luna (derecha).
    canvas.drawCircle(
      Offset(w * 0.06, h * 0.10),
      h * 0.22,
      Paint()..color = const Color(0x44FFE066),
    );
    canvas.drawCircle(
      Offset(w * 0.94, h * 0.10),
      h * 0.2,
      Paint()..color = const Color(0x33FFFFFF),
    );

    // Nubes.
    void cloud(double cx, double cy, double s) {
      final p = Paint()..color = const Color(0x88FFFFFF);
      canvas.drawCircle(Offset(cx, cy), s, p);
      canvas.drawCircle(Offset(cx + s * 1.1, cy + s * 0.15), s * 0.8, p);
      canvas.drawCircle(Offset(cx - s * 1.1, cy + s * 0.2), s * 0.7, p);
    }

    cloud(w * 0.28, h * 0.16, h * 0.035);
    cloud(w * 0.52, h * 0.92, h * 0.04);
    cloud(w * 0.15, h * 0.84, h * 0.03);

    // Estrellas a la derecha (la noche).
    final star = Paint()..color = const Color(0xCCFFFFFF);
    for (var i = 0; i < 14; i++) {
      final x = w * (0.72 + ((i * 29) % 26) / 100);
      final y = h * (((i * 47 + 7) % 90) / 100 + 0.04);
      _drawSparkle(canvas, Offset(x, y), 3.0 + (i % 3) * 1.5, star);
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPainter old) => false;
}

// ---------------------------------------------------------------------------
// Encabezado: botones, letrero de cielo y pestañas
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({
    required this.c,
    required this.button,
    required this.titleSize,
    required this.onTab,
    required this.onClose,
  });

  final TimesController c;
  final double button;
  final double titleSize;
  final ValueChanged<int> onTab;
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
                  child: _TimeSign(text: model.title, fontSize: titleSize),
                ),
                const SizedBox(height: 6),
                // Si no caben, las pestañas se encogen en vez de salirse.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _GroupTabs(
                    groups: model.groups,
                    current: c.groupIndex,
                    onTap: onTab,
                  ),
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

/// Letrero azul con un sol y una luna a los lados: el día y la noche.
class _TimeSign extends StatelessWidget {
  const _TimeSign({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 1.3,
        vertical: fontSize * 0.3,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_skyLight, _skyMid],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(color: _skyDark, offset: Offset(0, 4)),
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.wb_sunny_rounded,
            color: const Color(0xFFFFE066),
            size: fontSize * 1.1,
          ),
          SizedBox(width: fontSize * 0.5),
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: _outline(_skyDark, 1.6),
            ),
          ),
          SizedBox(width: fontSize * 0.5),
          Icon(
            Icons.nightlight_round,
            color: const Color(0xFFFFF3B0),
            size: fontSize * 1.05,
          ),
        ],
      ),
    );
  }
}

/// Una pestaña por grupo; la activa se pinta del color de su grupo.
class _GroupTabs extends StatelessWidget {
  const _GroupTabs({
    required this.groups,
    required this.current,
    required this.onTap,
  });

  final List<TimeGroup> groups;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < groups.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          _TabChip(
            group: groups[i],
            selected: i == current,
            onTap: () => onTap(i),
          ),
        ],
      ],
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.group,
    required this.selected,
    required this.onTap,
  });

  final TimeGroup group;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = group.color;

    return Semantics(
      button: true,
      selected: selected,
      label: group.title,
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(220),
            gradient: selected
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_lighter(color, 0.2), color],
                  )
                : null,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? Colors.white : Colors.white70,
              width: selected ? 2.5 : 1.5,
            ),
            boxShadow: selected
                ? [BoxShadow(color: _darker(color, 0.35), offset: const Offset(0, 3))]
                : const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 3,
                      offset: Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                group.icon,
                size: 18,
                color: selected ? Colors.white : color,
              ),
              const SizedBox(width: 5),
              Text(
                group.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: selected ? Colors.white : _darker(color, 0.3),
                  shadows: selected ? _outline(_darker(color, 0.45), 1) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escenario: las fichas del grupo elegido
// ---------------------------------------------------------------------------

class _Stage extends StatelessWidget {
  const _Stage({required this.c, required this.animation});

  final TimesController c;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final group = c.group;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: _GroupCards(
        key: ValueKey(group.id),
        c: c,
        group: group,
        animation: animation,
      ),
    );
  }
}

class _GroupCards extends StatelessWidget {
  const _GroupCards({
    super.key,
    required this.c,
    required this.group,
    required this.animation,
  });

  final TimesController c;
  final TimeGroup group;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final items = group.items;
    final n = items.length;

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final gap = (w * 0.015).clamp(8.0, 18.0);

        // Horizontal: todas las fichas en una sola fila, tan grandes como
        // permita la altura. Angosta: 2 o 3 columnas con desplazamiento.
        final wide = w >= 560;
        final cols = wide ? n : math.min(n, w >= 420 ? 3 : 2);

        var tileW = math.min((w - 24 - gap * (cols - 1)) / cols, 300.0);
        double tileH;
        if (wide) {
          tileW = math.min(tileW, h * 0.95);
          tileH = math.min(h - 24, tileW * 1.45);
        } else {
          tileH = tileW * 1.15;
        }

        return Center(
          child: SingleChildScrollView(
            // Margen para que no se recorten las sombras ni el brillo.
            padding: const EdgeInsets.all(12),
            child: Wrap(
              alignment: WrapAlignment.center,
              runAlignment: WrapAlignment.center,
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var i = 0; i < n; i++)
                  SizedBox(
                    width: tileW,
                    height: tileH,
                    child: Aparece(
                      animacion: animation,
                      inicio: i * 0.12,
                      child: _TimeTile(
                        item: items[i],
                        selected: items[i].id == c.selectedId,
                        onTap: () => c.select(items[i]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Ficha de un tiempo
// ---------------------------------------------------------------------------

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final TimeItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${item.meaning}, ${item.word}',
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final h = box.maxHeight;
              final radius = (w * 0.16).clamp(16.0, 30.0);
              final circle = math.min(w * 0.6, h * 0.36).clamp(40.0, 96.0);
              final wordFont = (w * 0.19).clamp(16.0, 36.0);
              final pillFont = (w * 0.1).clamp(12.0, 20.0);
              final badge = (w * 0.16).clamp(20.0, 32.0);
              final edge = item.colorEnd;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [item.color, item.colorEnd],
                        ),
                        borderRadius: BorderRadius.circular(radius),
                        // Dorado: el tiempo elegido y los "presentes".
                        border: Border.all(
                          color: (selected || item.isNow) ? _gold : Colors.white,
                          width: selected ? 5 : 3.5,
                        ),
                        boxShadow: [
                          if (selected)
                            BoxShadow(
                              color: item.color.withAlpha(230),
                              blurRadius: 22,
                              spreadRadius: 3,
                            )
                          else ...[
                            BoxShadow(
                              color: _darker(edge, 0.3),
                              offset: const Offset(0, 5),
                            ),
                            const BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 9),
                            ),
                          ],
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(radius - 3),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Burbujas (y estrellitas) de fondo.
                            CustomPaint(
                              painter: _DecorPainter(sparkle: item.sparkle),
                            ),
                            // Brillo en la parte de arriba.
                            Align(
                              alignment: Alignment.topCenter,
                              child: FractionallySizedBox(
                                heightFactor: 0.42,
                                widthFactor: 1,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white.withAlpha(95),
                                        Colors.white.withAlpha(0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                w * 0.06,
                                h * 0.07,
                                w * 0.06,
                                h * 0.07,
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: _EmojiCircle(
                                        emoji: item.emoji,
                                        size: circle,
                                        selected: selected,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: h * 0.03),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      item.word,
                                      maxLines: 1,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: wordFont,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        shadows: [
                                          ..._outline(_darker(edge, 0.55), 1.8),
                                          const Shadow(
                                            color: Colors.black38,
                                            blurRadius: 4,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: h * 0.035),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: pillFont * 1.0,
                                        vertical: pillFont * 0.22,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 4,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        item.meaning,
                                        maxLines: 1,
                                        style: TextStyle(
                                          fontSize: pillFont,
                                          fontWeight: FontWeight.w900,
                                          color: _darker(edge, 0.25),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Altavoz: indica cuál se está escuchando.
                  if (selected)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: badge,
                        height: badge,
                        decoration: BoxDecoration(
                          color: _darker(edge, 0.1),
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

/// Círculo blanco con brillo y el emoji; salta al tocar la ficha.
class _EmojiCircle extends StatelessWidget {
  const _EmojiCircle({
    required this.emoji,
    required this.size,
    required this.selected,
  });

  final String emoji;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.15 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withAlpha(140),
              blurRadius: 14,
              spreadRadius: 3,
            ),
            const BoxShadow(
              color: Colors.black26,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: EdgeInsets.all(size * 0.1),
            child: Text(emoji, style: TextStyle(fontSize: size * 0.62)),
          ),
        ),
      ),
    );
  }
}

/// Burbujas translúcidas y, si se pide, estrellitas de fondo en la ficha.
class _DecorPainter extends CustomPainter {
  const _DecorPainter({required this.sparkle});

  final bool sparkle;

  static const _stars = [
    Offset(0.14, 0.13),
    Offset(0.84, 0.20),
    Offset(0.90, 0.58),
    Offset(0.10, 0.52),
    Offset(0.68, 0.07),
    Offset(0.22, 0.82),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bubble = Paint()..color = Colors.white.withAlpha(30);
    canvas.drawCircle(Offset(w * 0.95, h * 0.88), w * 0.42, bubble);
    canvas.drawCircle(Offset(w * 0.04, h * 0.98), w * 0.3, bubble);
    canvas.drawCircle(
      Offset(w * 0.12, h * 0.2),
      w * 0.12,
      Paint()..color = Colors.white.withAlpha(24),
    );

    if (sparkle) {
      final star = Paint()..color = Colors.white.withAlpha(210);
      for (var i = 0; i < _stars.length; i++) {
        _drawSparkle(
          canvas,
          Offset(w * _stars[i].dx, h * _stars[i].dy),
          w * (0.035 + (i % 3) * 0.012),
          star,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DecorPainter old) => old.sparkle != sparkle;
}