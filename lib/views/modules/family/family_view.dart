import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/family_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../models/family_model.dart';
import '../../widgets/module_header.dart' show mostrarDialogoSalir;
import '../../widgets/widgets_toys.dart';

Color _darker(Color c, [double t = 0.3]) => Color.lerp(c, Colors.black, t)!;

class FamilyView extends StatefulWidget {
  const FamilyView({super.key});

  @override
  State<FamilyView> createState() => _FamilyViewState();
}

class _FamilyViewState extends State<FamilyView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _confirmExit(FamilyController c) async {
    final exit = await mostrarDialogoSalir(context, c.model.common);
    if (exit) await c.closeApp();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FamilyController>();
    final model = c.model;

    return Scaffold(
      backgroundColor: const Color(0xFF1A2B4C),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundFamily,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const _FallbackBackground(),
          ),
          Container(color: Colors.black.withValues(alpha: 0.1)),
          
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final h = box.maxHeight;
                final w = box.maxWidth;
                final margin = (w * 0.02).clamp(8.0, 24.0);
                final button = (h * 0.12).clamp(40.0, 56.0);
                final titleSize = (h * 0.065).clamp(24.0, 40.0);

                return Padding(
                  padding: EdgeInsets.all(margin),
                  child: Column(
                    children: [
                      _Header(
                        model: model,
                        button: button,
                        titleSize: titleSize,
                        onBack: () => c.back(context),
                        onHome: () => c.goHome(context),
                        onClose: () => _confirmExit(c),
                      ),
                      SizedBox(height: (h * 0.02).clamp(4.0, 14.0)),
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

class _FallbackBackground extends StatelessWidget {
  const _FallbackBackground();
  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F172A), Color(0xFF1A2B4C), Color(0xFF2A3B5C)],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Encabezado Colorido (Reutilizado de Colores)
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({
    required this.model,
    required this.button,
    required this.titleSize,
    required this.onBack,
    required this.onHome,
    required this.onClose,
  });

  final FamilyModel model;
  final double button;
  final double titleSize;
  final VoidCallback onBack;
  final VoidCallback onHome;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final gap = button * 0.2;
    final side = button * 2 + gap;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: side,
          child: Row(
            children: [
              _ColorfulButton(
                icon: Icons.arrow_back_rounded,
                label: model.backLabel,
                size: button,
                color: const Color(0xFFFFB300),
                onTap: onBack,
              ),
              SizedBox(width: gap),
              _ColorfulButton(
                icon: Icons.home_rounded,
                label: model.homeLabel,
                size: button,
                color: const Color(0xFF4CAF50),
                onTap: onHome,
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _ColorfulTitle(text: model.title, fontSize: titleSize),
            ),
          ),
        ),
        SizedBox(
          width: side,
          child: Align(
            alignment: Alignment.topRight,
            child: _ColorfulButton(
              icon: Icons.close_rounded,
              label: model.closeLabel,
              size: button,
              color: const Color(0xFFE53935),
              onTap: onClose,
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorfulButton extends StatelessWidget {
  const _ColorfulButton({
    required this.icon,
    required this.label,
    required this.size,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final double size;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Presionable(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(size * 0.3),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: _darker(color, 0.4),
                  offset: const Offset(0, 5),
                  blurRadius: 0,
                ),
                const BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: size * 0.55),
          ),
        ),
      ),
    );
  }
}

class _ColorfulTitle extends StatelessWidget {
  const _ColorfulTitle({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    const colors = [
      Color(0xFFFF9800), // Naranja
      Color(0xFF4CAF50), // Verde
      Color(0xFF2196F3), // Azul
      Color(0xFF9C27B0), // Morado
      Color(0xFFE91E63), // Rosado
      Color(0xFFF44336), // Rojo
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < text.length; i++)
          Text(
            text[i],
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: text[i] == ' ' ? Colors.transparent : colors[i % colors.length],
              shadows: const [
                // Contorno OSCURO para que resalte sobre fondos claros
                Shadow(color: Color(0xFF2C2C2C), offset: Offset(-2.5, -2.5), blurRadius: 0),
                Shadow(color: Color(0xFF2C2C2C), offset: Offset(2.5, -2.5), blurRadius: 0),
                Shadow(color: Color(0xFF2C2C2C), offset: Offset(-2.5, 2.5), blurRadius: 0),
                Shadow(color: Color(0xFF2C2C2C), offset: Offset(2.5, 2.5), blurRadius: 0),
                // Sombra inferior sólida para darle efecto de relieve
                Shadow(color: Color(0xFF2C2C2C), offset: Offset(0, 4), blurRadius: 0),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Escenario Principal y Tarjetas de la Familia
// ---------------------------------------------------------------------------

class _Stage extends StatelessWidget {
  const _Stage({required this.c, required this.animation});

  final FamilyController c;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12, width: 1.5),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 30),
        child: _FamilyGrid(
          items: c.model.items,
          animation: animation,
          onPlay: c.playItem,
        ),
      ),
    );
  }
}

class _FamilyGrid extends StatelessWidget {
  const _FamilyGrid({
    required this.items,
    required this.animation,
    required this.onPlay,
  });

  final List<FamilyItem> items;
  final Animation<double> animation;
  final ValueChanged<int> onPlay;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth > 1000 ? 7 : (box.maxWidth > 700 ? 4 : (box.maxWidth > 500 ? 3 : 2));
        final rows = (items.length / cols).ceil();

        final cellW = (box.maxWidth / cols) * 0.9;
        final cellH = cellW * 1.4;

        final lines = <Widget>[];
        for (var r = 0; r < rows; r++) {
          final cells = <Widget>[];
          for (var k = 0; k < cols; k++) {
            final i = r * cols + k;
            if (i >= items.length) {
              cells.add(SizedBox(width: cellW, height: cellH));
              continue;
            }

            cells.add(
              SizedBox(
                width: cellW,
                height: cellH,
                child: Aparece(
                  animacion: animation,
                  inicio: math.min(0.5, i * 0.03),
                  child: _FamilyCard(
                    item: items[i],
                    onPlay: () => onPlay(i),
                  ),
                ),
              ),
            );
          }

          lines.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: cells,
              ),
            ),
          );
        }

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: lines,
        );
      },
    );
  }
}

class _FamilyCard extends StatelessWidget {
  const _FamilyCard({
    required this.item,
    required this.onPlay,
  });

  final FamilyItem item;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: item.color, width: 4),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, right: 6, top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: onPlay,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 16),
                  ),
                ),
                CustomPaint(
                  size: const Size(20, 20),
                  painter: _RopePainter(color: _darker(item.color, 0.3)),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Image.asset(
                item.image,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Icon(Icons.person, size: 50, color: item.color.withValues(alpha: 0.5)),
                ),
              ),
            ),
          ),
          
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.word,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.meaning,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: item.color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RopePainter extends CustomPainter {
  final Color color;
  _RopePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width / 2, size.height * 0.6);
    path.addOval(Rect.fromCircle(center: Offset(size.width / 2, size.height * 0.8), radius: size.width * 0.2));
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RopePainter old) => old.color != color;
}