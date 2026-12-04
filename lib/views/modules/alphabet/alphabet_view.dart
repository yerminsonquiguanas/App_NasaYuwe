import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../controllers/alphabet_controller.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../models/alphabet_model.dart';
import '../../widgets/module_header.dart';
import '../../widgets/widgets_toys.dart';

const _cream = Color(0xFFF6EFDD);
const _gold = Color(0xFFB8801F);
const _ink = Color(0xFF4A3F35);

class AlphabetView extends StatefulWidget {
  const AlphabetView({super.key});

  @override
  State<AlphabetView> createState() => _AlphabetViewState();
}

class _AlphabetViewState extends State<AlphabetView>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    // Los botones aparecen escalonados al abrir la pantalla.
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AlphabetController>();
    final model = c.model;

    return Scaffold(
      backgroundColor: _cream,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundAlphabet,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const _FallbackBackground(),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final h = box.maxHeight;
                final w = box.maxWidth;
                final margin = (w * 0.02).clamp(8.0, 24.0);
                final button = (h * 0.12).clamp(40.0, 56.0);
                final titleSize = (h * 0.07).clamp(20.0, 36.0);
                final gap = (h * 0.015).clamp(4.0, 12.0);

                return Padding(
                  padding: EdgeInsets.all(margin),
                  child: Column(
                    children: [
                      // Volver y casa a la izquierda, X a la derecha.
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
                      Expanded(
                        child: _Sections(
                          model: model,
                          selectedId: c.selectedId,
                          scroll: _scroll,
                          animation: _anim,
                          onTap: c.play,
                        ),
                      ),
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

/// Fondo de respaldo (cielo pastel) mientras no exista la imagen.
class _FallbackBackground extends StatelessWidget {
  const _FallbackBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF6DD), Color(0xFFD9EAF6)],
        ),
      ),
    );
  }
} 

// ---------------------------------------------------------------------------
// Secciones y cuadrícula
// ---------------------------------------------------------------------------

class _Sections extends StatelessWidget {
  const _Sections({
    required this.model,
    required this.selectedId,
    required this.scroll,
    required this.animation,
    required this.onTap,
  });

  final AlphabetModel model;
  final String? selectedId;
  final ScrollController scroll;
  final Animation<double> animation;
  final ValueChanged<AlphabetLetter> onTap;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return LayoutBuilder(
      builder: (context, box) {
        // Se deja un margen a la derecha para la barra de desplazamiento.
        final available = box.maxWidth - 14;
        // De 3 a 6 columnas, según el ancho. Con 7 se repetirían colores.
        final columns = (available / 170).floor().clamp(3, 6);
        const spacing = 10.0;
        final cellW =
            ((available - spacing * (columns - 1)) / columns).floorToDouble();
        final size = (cellW * 0.42).clamp(52.0, 84.0);
        final cellH = size + 10;
        final titleSize = (size * 0.32).clamp(16.0, 24.0);

        final children = <Widget>[];
        var done = 0;

        for (final section in model.sections) {
          final first = done;
          done += section.letters.length;

          children
            ..add(_SectionTitle(text: section.title, size: titleSize))
            ..add(const SizedBox(height: 10))
            ..add(
              Wrap(
                spacing: spacing,
                runSpacing: 12,
                children: [
                  for (var i = 0; i < section.letters.length; i++)
                    SizedBox(
                      width: cellW,
                      height: cellH,
                      child: Aparece(
                        animacion: animation,
                        inicio: math.min(0.55, (first + i) * 0.014),
                        child: _LetterCell(
                          letter: section.letters[i],
                          size: size,
                          dpr: dpr,
                          selected: section.letters[i].id == selectedId,
                          onTap: () => onTap(section.letters[i]),
                        ),
                      ),
                    ),
                ],
              ),
            )
            ..add(const SizedBox(height: 18));
        }

        return Scrollbar(
          controller: scroll,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: scroll,
            padding: const EdgeInsets.only(right: 14, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text, required this.size});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w900,
            color: _gold,
            shadows: const [Shadow(color: Colors.white70, blurRadius: 3)],
          ),
        ),
        const SizedBox(height: 3),
        Container(
          width: 56,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0x66B8801F),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Una letra: adorno opcional + botón
// ---------------------------------------------------------------------------

class _LetterCell extends StatelessWidget {
  const _LetterCell({
    required this.letter,
    required this.size,
    required this.dpr,
    required this.selected,
    required this.onTap,
  });

  final AlphabetLetter letter;
  final double size;
  final double dpr;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sticker = letter.sticker;
    final stickerSize = size * 0.62;

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sticker != null) ...[
              SizedBox(
                width: stickerSize,
                height: stickerSize,
                child: Image.asset(
                  sticker,
                  fit: BoxFit.contain,
                  cacheWidth: (stickerSize * dpr).round(),
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              SizedBox(width: size * 0.12),
            ],
            _LetterButton(
              letter: letter,
              size: size,
              selected: selected,
              onTap: onTap,
            ),
          ],
        ),
      ),
    );
  }
}

/// Botón redondo de fieltro: anillo de color, centro crema con costura.
class _LetterButton extends StatelessWidget {
  const _LetterButton({
    required this.letter,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final AlphabetLetter letter;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ring = size * 0.09;

    return Semantics(
      button: true,
      selected: selected,
      label: letter.label,
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: letter.color,
              boxShadow: [
                if (selected)
                  BoxShadow(color: letter.color, blurRadius: 14, spreadRadius: 2)
                else
                  const BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 4),
                  ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(ring),
              child: CustomPaint(
                foregroundPainter: _CircleStitchPainter(size * 0.07),
                child: Container(
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFBF7EC), Color(0xFFE6DCC4)],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(size * 0.14),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        letter.label.toUpperCase(),
                        style: TextStyle(
                          fontSize: size * 0.42,
                          fontWeight: FontWeight.w900,
                          color: _ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Costura punteada circular (sin imágenes).
class _CircleStitchPainter extends CustomPainter {
  const _CircleStitchPainter(this.inset);

  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(inset);
    if (rect.width <= 0 || rect.height <= 0) return;

    final path = Path()..addOval(rect);
    final paint = Paint()
      ..color = const Color(0x66805A2B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    const dash = 4.0;
    const space = 3.5;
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
  bool shouldRepaint(covariant _CircleStitchPainter old) =>
      old.inset != inset;
}