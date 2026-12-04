import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/colors_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../models/colors_model.dart';
import '../../widgets/module_header.dart' show mostrarDialogoSalir;
import '../../widgets/widgets_toys.dart';

// Función auxiliar para oscurecer colores (usada en sombras)
Color _darker(Color c, [double t = 0.3]) => Color.lerp(c, Colors.black, t)!;

class ColorsView extends StatefulWidget {
  const ColorsView({super.key});

  @override
  State<ColorsView> createState() => _ColorsViewState();
}

class _ColorsViewState extends State<ColorsView>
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

  Future<void> _confirmExit(ColorsController c) async {
    final exit = await mostrarDialogoSalir(context, c.model.common);
    if (exit) await c.closeApp();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ColorsController>();
    final model = c.model;

    return Scaffold(
      backgroundColor: const Color(0xFF1A2B4C),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundColors,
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
// NUEVO ENCABEZADO COLORIDO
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

  final ColorsModel model;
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
                color: const Color(0xFFFFB300), // Amarillo/Naranja
                onTap: onBack,
              ),
              SizedBox(width: gap),
              _ColorfulButton(
                icon: Icons.home_rounded,
                label: model.homeLabel,
                size: button,
                color: const Color(0xFF4CAF50), // Verde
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
              color: const Color(0xFFE53935), // Rojo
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
// CUADRÍCULA Y TARJETAS
// ---------------------------------------------------------------------------

class _Stage extends StatelessWidget {
  const _Stage({required this.c, required this.animation});

  final ColorsController c;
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
        child: _ColorGrid(
          items: c.model.items,
          selectedIndex: c.selectedIndex,
          animation: animation,
          onTap: c.select,
        ),
      ),
    );
  }
}

class _ColorGrid extends StatelessWidget {
  const _ColorGrid({
    required this.items,
    required this.selectedIndex,
    required this.animation,
    required this.onTap,
  });

  final List<ColorItem> items;
  final int selectedIndex;
  final Animation<double> animation;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth > 900 ? 5 : (box.maxWidth > 600 ? 4 : 3);
        final rows = (items.length / cols).ceil();

        final cellW = (box.maxWidth / cols) * 0.92;
        final cellH = cellW * 1.15;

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
                  inicio: math.min(0.5, i * 0.05),
                  child: _ColorCard(
                    item: items[i],
                    selected: i == selectedIndex,
                    onTap: () => onTap(i),
                  ),
                ),
              ),
            );
          }

          lines.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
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

class _ColorCard extends StatelessWidget {
  const _ColorCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ColorItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = item.color.computeLuminance() < 0.5;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Semantics(
      button: true,
      selected: selected,
      label: '${item.meaning}, ${item.word}',
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          child: Container(
            decoration: BoxDecoration(
              color: item.color,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? Colors.white : Colors.white70,
                width: selected ? 4 : 2,
              ),
              boxShadow: [
                if (selected)
                  BoxShadow(
                    color: item.color.withValues(alpha: 0.8),
                    blurRadius: 15,
                    spreadRadius: 3,
                  )
                else
                  const BoxShadow(
                    color: Colors.black45,
                    blurRadius: 6,
                    offset: Offset(0, 4),
                  ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          item.emoji,
                          style: const TextStyle(fontSize: 70),
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.15),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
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
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: textColor,
                          ),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.meaning,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textColor.withValues(alpha: 0.8),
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
    );
  }
}