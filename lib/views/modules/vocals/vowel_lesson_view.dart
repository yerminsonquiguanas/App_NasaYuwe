import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/vowel_lesson_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/vowel_lesson_model.dart';
import '../../widgets/module_header.dart';
import '../../widgets/widgets_toys.dart';

const _navy = Color(0xFF16355E);
const _cream = Color(0xFFF3E7CE);
const _ink = Color(0xFF1B2B45);
const _green = Color(0xFF2E9E4F);
const _stitchOnCream = Color(0x66805A2B);

Color _darker(Color c, [double t = 0.35]) => Color.lerp(c, Colors.black, t)!;
Color _lighter(Color c, [double t = 0.25]) => Color.lerp(c, Colors.white, t)!;

class VowelLessonView extends StatefulWidget {
  const VowelLessonView({super.key});

  @override
  State<VowelLessonView> createState() => _VowelLessonViewState();
}

class _VowelLessonViewState extends State<VowelLessonView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    // Los botones de vocal aparecen uno tras otro al abrir.
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<VowelLessonController>();
    final model = c.model;

    return Scaffold(
      backgroundColor: AppColors.backgroundHome,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundFieltro,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: AppColors.backgroundHome),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final h = box.maxHeight;
                final w = box.maxWidth;
                final margin = (w * 0.02).clamp(8.0, 24.0);
                final button = (h * 0.12).clamp(40.0, 56.0);
                final titleSize = (h * 0.07).clamp(20.0, 36.0);
                final vowelH = (h * 0.11).clamp(38.0, 64.0);
                final navH = (h * 0.10).clamp(40.0, 60.0);
                final gap = (h * 0.015).clamp(4.0, 12.0);

                return Padding(
                  padding: EdgeInsets.all(margin),
                  child: Column(
                    children: [
                      EncabezadoModulo(
                        titulo: model.title,
                        textos: model.common,
                        tamanoBoton: button,
                        tamanoTitulo: titleSize,
                        onVolver: () => c.back(context),
                        onInicio: () => c.goHome(context),
                        onCerrar: c.closeApp,
                      ),
                      SizedBox(height: gap),
                      SizedBox(
                        height: vowelH,
                        child: _VowelRow(
                          vowels: model.vowels,
                          selected: c.current.vowel,
                          height: vowelH,
                          animation: _anim,
                          onTap: c.selectVowel,
                        ),
                      ),
                      SizedBox(height: gap),
                      // Todo el espacio restante es para la imagen.
                      Expanded(child: _Stage(c: c)),
                      SizedBox(height: gap),
                      SizedBox(height: navH, child: _NavBar(c: c, height: navH)),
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
// Costuras de fieltro (punteado dibujado por código, sin imágenes)
// ---------------------------------------------------------------------------

class _Stitched extends StatelessWidget {
  const _Stitched({
    required this.radius,
    required this.child,
    this.inset = 5,
    this.color = const Color(0x99FFFFFF),
  });

  final double radius;
  final double inset;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _StitchPainter(radius, inset, color),
      child: child,
    );
  }
}

class _StitchPainter extends CustomPainter {
  const _StitchPainter(this.radius, this.inset, this.color);

  final double radius;
  final double inset;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= inset * 2 || size.height <= inset * 2) return;

    final rect = (Offset.zero & size).deflate(inset);
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(math.max(0.0, radius - inset)),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    const dash = 6.0;
    const space = 5.0;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + dash, metric.length)),
          paint,
        );
        d += dash + space;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StitchPainter old) =>
      old.radius != radius || old.inset != inset || old.color != color;
}

// ---------------------------------------------------------------------------
// Botones de vocal
// ---------------------------------------------------------------------------

class _VowelRow extends StatelessWidget {
  const _VowelRow({
    required this.vowels,
    required this.selected,
    required this.height,
    required this.animation,
    required this.onTap,
  });

  final List<VowelLetter> vowels;
  final String selected;
  final double height;
  final Animation<double> animation;
  final ValueChanged<VowelLetter> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < vowels.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Aparece(
              animacion: animation,
              inicio: i * 0.12,
              child: _VowelButton(
                vowel: vowels[i],
                selected: vowels[i].letter == selected,
                height: height,
                onTap: () => onTap(vowels[i]),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _VowelButton extends StatelessWidget {
  const _VowelButton({
    required this.vowel,
    required this.selected,
    required this.height,
    required this.onTap,
  });

  final VowelLetter vowel;
  final bool selected;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // La vocal activa brilla; las demás se apagan un poco.
    final base =
        selected ? vowel.color : Color.lerp(vowel.color, _navy, 0.45)!;

    return Semantics(
      button: true,
      selected: selected,
      label: vowel.letter,
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: _Stitched(
          radius: 14,
          color: Colors.white70,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_lighter(base), base],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? Colors.white : Colors.white24,
                width: selected ? 3 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: selected ? vowel.color : Colors.black26,
                  blurRadius: selected ? 10 : 4,
                  offset: selected ? Offset.zero : const Offset(0, 3),
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                vowel.letter,
                style: TextStyle(
                  fontSize: height * 0.62,
                  fontWeight: FontWeight.w900,
                  color: _darker(vowel.color, 0.55),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escenario: imagen grande + tarjeta de la palabra
// ---------------------------------------------------------------------------

class _Stage extends StatelessWidget {
  const _Stage({required this.c});

  final VowelLessonController c;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        // Todo el contenido de la tarjeta crece o se encoge con la altura.
        final scale = (h / 300).clamp(0.7, 1.4);

        if (w >= 560) {
          // Horizontal: imagen a la izquierda (toda la altura) y tarjeta
          // a la derecha. Todo el grupo queda centrado.
          final imageW = math.min(h * 0.75, w * 0.65);
          final infoW = (w * 0.38).clamp(220.0, 460.0);
          final gap = (w * 0.025).clamp(12.0, 28.0);

          return Center(
            child: SizedBox(
              width: imageW + gap + infoW,
              height: h,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: imageW, child: _ImageCard(c: c)),
                  SizedBox(width: gap),
                  SizedBox(
                    width: infoW,
                    child: Center(child: _InfoCard(c: c, scale: scale)),
                  ),
                ],
              ),
            ),
          );
        }

        // Pantalla angosta: la tarjeta pasa debajo de la imagen.
        return Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 0.75,
                  child: _ImageCard(c: c),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _InfoCard(c: c, scale: scale * 0.85),
          ],
        );
      },
    );
  }
}

/// La imagen del ejemplo, montada como una foto pegada sobre fieltro.
/// Al tocarla suena la palabra.
class _ImageCard extends StatelessWidget {
  const _ImageCard({required this.c});

  final VowelLessonController c;

  @override
  Widget build(BuildContext context) {
    final example = c.current;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Semantics(
      button: true,
      label: example.meaning,
      excludeSemantics: true,
      child: Presionable(
        onTap: c.playWord,
        child: _Stitched(
          radius: 26,
          inset: 5,
          color: _stitchOnCream,
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: _cream,
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 8,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              // Blanco puro: se funde con el fondo de las imágenes (.jpg).
              child: ColoredBox(
                color: Colors.white,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final h = box.maxHeight;
                    final badge = (h * 0.14).clamp(28.0, 44.0);

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.92, end: 1)
                                  .animate(anim),
                              child: child,
                            ),
                          ),
                          child: SizedBox.expand(
                            key: ValueKey(example.image),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              // Se decodifica al alto real en pantalla.
                              child: Image.asset(
                                example.image,
                                fit: BoxFit.contain,
                                cacheHeight:
                                    h.isFinite ? (h * dpr).round() : null,
                                errorBuilder: (_, __, ___) =>
                                    _ImagePlaceholder(label: example.meaning),
                              ),
                            ),
                          ),
                        ),
                        // Pista de que se puede tocar para escuchar.
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            width: badge,
                            height: badge,
                            decoration: BoxDecoration(
                              color: _green,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.volume_up_rounded,
                              color: Colors.white,
                              size: badge * 0.6,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_outlined, size: 72, color: Colors.grey.shade400),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de fieltro con la vocal, la palabra (con su vocal resaltada),
/// el significado y el botón ESCUCHAR.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.c, required this.scale});

  final VowelLessonController c;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final example = c.current;
    final vowel = c.currentVowel;
    final tint = _darker(vowel.color);
    final word = example.word;
    // Resalta la vocal solo si la palabra empieza con ella.
    final n = word.toLowerCase().startsWith(vowel.letter)
        ? vowel.letter.length
        : 0;

    return _Stitched(
      radius: 22,
      inset: 6,
      color: _stitchOnCream,
      child: Container(
        padding: EdgeInsets.all(14 * scale),
        decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Colors.black45,
              blurRadius: 8,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _VowelChip(
                  letter: vowel.letter,
                  color: vowel.color,
                  size: 56 * scale,
                ),
                SizedBox(width: 12 * scale),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text.rich(
                          TextSpan(
                            style: TextStyle(
                              fontSize: 40 * scale,
                              fontWeight: FontWeight.w900,
                              color: _ink,
                            ),
                            children: [
                              TextSpan(
                                text: word.substring(0, n),
                                style: TextStyle(color: tint),
                              ),
                              TextSpan(text: word.substring(n)),
                            ],
                          ),
                          maxLines: 1,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          example.meaning,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 22 * scale,
                            fontStyle: FontStyle.italic,
                            color: _ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 14 * scale),
            _ListenButton(
              label: c.model.listenLabel,
              height: 48 * scale,
              onTap: c.playWord,
            ),
          ],
        ),
      ),
    );
  }
}

/// Ficha cuadrada con la vocal, del color de su botón.
class _VowelChip extends StatelessWidget {
  const _VowelChip({
    required this.letter,
    required this.color,
    required this.size,
  });

  final String letter;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.22;

    return _Stitched(
      radius: radius,
      inset: 4,
      color: Colors.white70,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_lighter(color), color],
          ),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 3)),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            letter,
            style: TextStyle(
              fontSize: size * 0.62,
              fontWeight: FontWeight.w900,
              color: _darker(color, 0.55),
            ),
          ),
        ),
      ),
    );
  }
}

class _ListenButton extends StatelessWidget {
  const _ListenButton({
    required this.label,
    required this.height,
    required this.onTap,
  });

  final String label;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: _Stitched(
          radius: height / 2,
          color: Colors.white70,
          child: Container(
            height: height,
            width: double.infinity,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: height * 0.3),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF6FCF6A), _green],
              ),
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(color: _darker(_green, 0.3), offset: const Offset(0, 3)),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.volume_up_rounded,
                    color: Colors.white,
                    size: height * 0.55,
                  ),
                  SizedBox(width: height * 0.15),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: height * 0.38,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Barra inferior: ANTERIOR · puntos y contador · SIGUIENTE
// ---------------------------------------------------------------------------

class _NavBar extends StatelessWidget {
  const _NavBar({required this.c, required this.height});

  final VowelLessonController c;
  final double height;

  @override
  Widget build(BuildContext context) {
    final model = c.model;
    final colors = [
      for (final e in model.examples) model.vowelOf(e.vowel).color,
    ];

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: _NavButton(
            label: model.previousLabel,
            icon: Icons.chevron_left_rounded,
            iconFirst: true,
            enabled: c.hasPrevious,
            height: height,
            onTap: c.previous,
          ),
        ),
        Expanded(
          flex: 4,
          child: Center(
            // Si el espacio es poco, los puntos se encogen en vez de salirse.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Dots(colors: colors, current: c.index, onTap: c.goTo),
                  Text(
                    '${c.index + 1} / ${c.total}',
                    style: TextStyle(
                      fontSize: (height * 0.34).clamp(14.0, 22.0),
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: _NavButton(
            label: model.nextLabel,
            icon: Icons.chevron_right_rounded,
            iconFirst: false,
            enabled: c.hasNext,
            height: height,
            onTap: c.next,
          ),
        ),
      ],
    );
  }
}

/// Botoncitos de colores que indican en qué ejemplo se está (tocables).
class _Dots extends StatelessWidget {
  const _Dots({
    required this.colors,
    required this.current,
    required this.onTap,
  });

  final List<Color> colors;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < colors.length; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: i == current ? 16 : 11,
                height: i == current ? 16 : 11,
                decoration: BoxDecoration(
                  color: colors[i],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: i == current ? 2.2 : 1.2,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.icon,
    required this.iconFirst,
    required this.enabled,
    required this.height,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool iconFirst;
  final bool enabled;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = enabled ? Colors.white : Colors.white38;
    final fontSize = (height * 0.36).clamp(13.0, 22.0);

    final content = [
      if (iconFirst) Icon(icon, color: color, size: fontSize * 1.5),
      Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      if (!iconFirst) Icon(icon, color: color, size: fontSize * 1.5),
    ];

    final button = _Stitched(
      radius: 16,
      color: enabled ? Colors.white54 : Colors.white24,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _navy,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12, width: 1.5),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: content),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: enabled ? Presionable(onTap: onTap, child: button) : button,
    );
  }
}