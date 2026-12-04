import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/numbers_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../models/numbers_model.dart';
import '../../widgets/module_header.dart' show mostrarDialogoSalir;
import '../../widgets/widgets_toys.dart';

const _woodLight = Color(0xFFC98A47);
const _woodMid = Color(0xFF8A5226);
const _woodDark = Color(0xFF4F2D14);
const _cream = Color(0xFFFFF1CC);

Color _darker(Color c, [double t = 0.3]) => Color.lerp(c, Colors.black, t)!;
Color _lighter(Color c, [double t = 0.25]) => Color.lerp(c, Colors.white, t)!;

/// Contorno alrededor del texto para que se lea sobre cualquier color.
List<Shadow> _outline(Color c, [double d = 1.2]) => [
      Shadow(color: c, offset: Offset(-d, -d)),
      Shadow(color: c, offset: Offset(d, -d)),
      Shadow(color: c, offset: Offset(-d, d)),
      Shadow(color: c, offset: Offset(d, d)),
    ];

class NumbersView extends StatefulWidget {
  const NumbersView({super.key});

  @override
  State<NumbersView> createState() => _NumbersViewState();
}

class _NumbersViewState extends State<NumbersView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    // Los botones aparecen escalonados al abrir y al cambiar de pestaña.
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


  // Muestra un diálogo de confirmación antes de cerrar la app.
  Future<void> _confirmExit(NumbersController c) async {
    final exit = await mostrarDialogoSalir(context, c.model.common);
    if (exit) await c.closeApp();
  }
  
  // Cambia de pestaña y reinicia la animación de aparición de los botones.
  void _selectTab(NumbersController c, int index) {
    if (index == c.tabIndex) return;
    c.selectTab(index);
    _anim.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<NumbersController>();
    final model = c.model;

    // La animación de aparición de los botones se reinicia al cambiar de pestaña.
    return Scaffold(
      backgroundColor: const Color(0xFFA9D17A),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundNumbers,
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
                final titleSize = (h * 0.055).clamp(18.0, 30.0);
                final tabSize = (h * 0.034).clamp(11.0, 16.0);
                final gap = (h * 0.02).clamp(4.0, 14.0);

                // El encabezado y el escenario ocupan todo el alto, con un margen alrededor.
                return Padding(
                  padding: EdgeInsets.all(margin),
                  child: Column(
                    children: [
                      _Header(
                        model: model,
                        tabIndex: c.tabIndex,
                        button: button,
                        titleSize: titleSize,
                        tabSize: tabSize,
                        onBack: () => c.back(context),
                        onHome: () => c.goHome(context),
                        onClose: () => _confirmExit(c),
                        onTab: (i) => _selectTab(c, i),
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

/// Fondo de respaldo (cielo y pradera) mientras no exista la imagen.
class _FallbackBackground extends StatelessWidget {
  const _FallbackBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFBFE3F2), Color(0xFFF3F0C8), Color(0xFFA9D17A)],
          stops: [0, 0.55, 1],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Encabezado de madera: botones, letrero y pestañas
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({
    required this.model,
    required this.tabIndex,
    required this.button,
    required this.titleSize,
    required this.tabSize,
    required this.onBack,
    required this.onHome,
    required this.onClose,
    required this.onTab,
  });

  final NumbersModel model;
  final int tabIndex;
  final double button;
  final double titleSize;
  final double tabSize;
  final VoidCallback onBack;
  final VoidCallback onHome;
  final VoidCallback onClose;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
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
              _WoodButton(
                icon: Icons.arrow_back_rounded,
                label: model.backLabel,
                size: button,
                onTap: onBack,
              ),
              SizedBox(width: gap),
              _WoodButton(
                icon: Icons.home_rounded,
                label: model.homeLabel,
                size: button,
                onTap: onHome,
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
                  child: _WoodSign(text: model.title, fontSize: titleSize),
                ),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < model.sections.length; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        _WoodTab(
                          label: model.sections[i].tabLabel,
                          selected: i == tabIndex,
                          fontSize: tabSize,
                          onTap: () => onTab(i),
                        ),
                      ],
                    ],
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
            child: _WoodButton(
              icon: Icons.close_rounded,
              label: model.closeLabel,
              size: button,
              onTap: onClose,
            ),
          ),
        ),
      ],
    );
  }
}

class _WoodButton extends StatelessWidget {
  const _WoodButton({
    required this.icon,
    required this.label,
    required this.size,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final double size;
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
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_woodLight, _woodMid],
              ),
              borderRadius: BorderRadius.circular(size * 0.26),
              border: Border.all(color: _woodDark, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: _cream, size: size * 0.58),
          ),
        ),
      ),
    );
  }
}

class _WoodSign extends StatelessWidget {
  const _WoodSign({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 1.5,
        vertical: fontSize * 0.22,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_woodLight, _woodMid],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _woodDark, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 4)),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: _cream,
          shadows: _outline(_woodDark, 1.4),
        ),
      ),
    );
  }
}

/// Pestaña de madera: la activa se ve clara y resaltada.
class _WoodTab extends StatelessWidget {
  const _WoodTab({
    required this.label,
    required this.selected,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(
            horizontal: fontSize * 1.1,
            vertical: fontSize * 0.45,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: selected
                  ? [_lighter(_woodLight, 0.2), _woodLight]
                  : const [_woodMid, _woodDark],
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? _cream : _woodDark,
              width: selected ? 2.5 : 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 4,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: selected ? _cream : const Color(0xFFD9B98F),
              shadows: selected ? _outline(_woodDark, 1) : null,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escenario: números a los lados y rodaja en el centro
// ---------------------------------------------------------------------------

class _Stage extends StatelessWidget {
  const _Stage({required this.c, required this.animation});

  final NumbersController c;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final items = c.section.items;
    final half = (items.length / 2).ceil();

    Widget grid(List<NumberItem> list, int offset) => _NumberGrid(
          items: list,
          offset: offset,
          selected: c.selectedIndex,
          animation: animation,
          onTap: c.select,
        );

    final slice = _DisplaySlice(
      item: c.current,
      listenLabel: c.model.listenLabel,
      onListen: c.playCurrent,
    );

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;

        if (w >= 700) {
          final gap = (w * 0.02).clamp(10.0, 28.0);
          final centerW = ((w - gap * 2) * 0.28).clamp(190.0, 340.0);
          final sideW = (w - gap * 2 - centerW) / 2;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: sideW, child: grid(items.sublist(0, half), 0)),
              SizedBox(width: gap),
              SizedBox(
                width: centerW,
                // La rodaja se dibuja a un tamaño base y se ajusta al espacio.
                child: Center(child: FittedBox(child: slice)),
              ),
              SizedBox(width: gap),
              SizedBox(width: sideW, child: grid(items.sublist(half), half)),
            ],
          );
        }

        // Pantalla angosta: rodaja arriba y todos los números debajo.
        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: math.min(h * 0.6, 280.0),
                child: Center(child: FittedBox(child: slice)),
              ),
              const SizedBox(height: 10),
              grid(items, 0),
            ],
          ),
        );
      },
    );
  }
}

/// Cuadrícula de botones numerados. Calcula su tamaño según el espacio.
class _NumberGrid extends StatelessWidget {
  const _NumberGrid({
    required this.items,
    required this.offset,
    required this.selected,
    required this.animation,
    required this.onTap,
  });

  final List<NumberItem> items;

  /// Posición global del primer elemento (para saber cuál está seleccionado).
  final int offset;
  final int selected;
  final Animation<double> animation;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // 10 números por lado → 5 columnas. 5 por lado → 3 columnas (más grandes).
        final cols = items.length > 5 ? 5 : 3;
        final rows = (items.length / cols).ceil();
        final cellW = box.maxWidth / cols;
        final cellH =
            box.hasBoundedHeight ? box.maxHeight / rows : double.infinity;
        final size = math.min(cellW * 0.82, cellH * 0.74).clamp(34.0, 100.0);
        final font = (size * 0.19).clamp(10.0, 15.0);

        final lines = <Widget>[];
        for (var r = 0; r < rows; r++) {
          final cells = <Widget>[];
          for (var k = 0; k < cols; k++) {
            final i = r * cols + k;
            if (i >= items.length) break;
            final global = offset + i;
            cells.add(
              SizedBox(
                width: cellW,
                child: Aparece(
                  animacion: animation,
                  inicio: math.min(0.5, global * 0.025),
                  child: _NumberCell(
                    item: items[i],
                    shape: i,
                    size: size,
                    font: font,
                    selected: global == selected,
                    onTap: () => onTap(global),
                  ),
                ),
              ),
            );
          }
          lines.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: cells,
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

class _NumberCell extends StatelessWidget {
  const _NumberCell({
    required this.item,
    required this.shape,
    required this.size,
    required this.font,
    required this.selected,
    required this.onTap,
  });

  final NumberItem item;
  final int shape;
  final double size;
  final double font;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${item.text}, ${item.word}',
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Token(item: item, shape: shape, size: size, selected: selected),
            SizedBox(height: size * 0.06),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.word,
                maxLines: 1,
                style: TextStyle(
                  fontSize: font,
                  fontWeight: FontWeight.w800,
                  color: _cream,
                  shadows: _outline(_woodDark, 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Forma orgánica del botón: hoja, piedra o rodaja, según su posición.
BorderRadius _shapeRadius(int variant, double s) {
  Radius r(double f) => Radius.circular(s * f);

  switch (variant % 5) {
    case 0: // hoja
      return BorderRadius.only(
        topLeft: r(0.55),
        topRight: r(0.12),
        bottomRight: r(0.55),
        bottomLeft: r(0.12),
      );
    case 1: // piedra
      return BorderRadius.only(
        topLeft: r(0.48),
        topRight: r(0.38),
        bottomRight: r(0.46),
        bottomLeft: r(0.34),
      );
    case 2: // piedra
      return BorderRadius.only(
        topLeft: r(0.36),
        topRight: r(0.5),
        bottomRight: r(0.4),
        bottomLeft: r(0.5),
      );
    case 3: // rodaja
      return BorderRadius.circular(s * 0.5);
    default: // hoja invertida
      return BorderRadius.only(
        topLeft: r(0.12),
        topRight: r(0.55),
        bottomRight: r(0.12),
        bottomLeft: r(0.55),
      );
  }
}

class _Token extends StatelessWidget {
  const _Token({
    required this.item,
    required this.shape,
    required this.size,
    required this.selected,
  });

  final NumberItem item;
  final int shape;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = item.color;

    return AnimatedScale(
      scale: selected ? 1.12 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: size,
        height: size,
        alignment: Alignment.center,
        padding: EdgeInsets.all(size * 0.12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_lighter(color), color, _darker(color, 0.18)],
          ),
          borderRadius: _shapeRadius(shape, size),
          border: Border.all(
            color: selected ? _cream : _woodMid,
            width: selected ? 3.5 : 3,
          ),
          boxShadow: [
            if (selected)
              BoxShadow(color: color, blurRadius: 14, spreadRadius: 2)
            else
              const BoxShadow(
                color: Colors.black38,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            item.text,
            style: TextStyle(
              fontSize: size * 0.46,
              fontWeight: FontWeight.w900,
              color: _cream,
              shadows: _outline(_darker(color, 0.55), 1.4),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rodaja central: número grande, nombre y botón ESCUCHAR
// ---------------------------------------------------------------------------

class _DisplaySlice extends StatelessWidget {
  const _DisplaySlice({
    required this.item,
    required this.listenLabel,
    required this.onListen,
  });

  final NumberItem item;
  final String listenLabel;
  final VoidCallback onListen;

  // Forma de tronco cortado (tamaño base 260 px de ancho).
  static const _outer = BorderRadius.only(
    topLeft: Radius.elliptical(130, 118),
    topRight: Radius.elliptical(112, 135),
    bottomRight: Radius.elliptical(135, 112),
    bottomLeft: Radius.elliptical(118, 130),
  );
  static const _inner = BorderRadius.only(
    topLeft: Radius.elliptical(121, 109),
    topRight: Radius.elliptical(103, 126),
    bottomRight: Radius.elliptical(126, 103),
    bottomLeft: Radius.elliptical(109, 121),
  );

  @override
  Widget build(BuildContext context) {
    final color = item.color;

    return SizedBox(
      width: 260,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF9A6030), _woodDark],
          ),
          borderRadius: _outer,
          boxShadow: [
            BoxShadow(
              color: Colors.black45,
              blurRadius: 10,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: _inner,
          child: Stack(
            children: [
              // Fondo del color del número, con anillos de tronco.
              Positioned.fill(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.2),
                      radius: 0.95,
                      colors: [_lighter(color, 0.18), color, _darker(color, 0.2)],
                    ),
                  ),
                ),
              ),
              Positioned.fill(child: CustomPaint(painter: _RingsPainter(color))),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 118,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.text,
                          style: TextStyle(
                            fontSize: 108,
                            height: 1.0,
                            fontWeight: FontWeight.w900,
                            color: _cream,
                            shadows: _outline(_darker(color, 0.6), 2.5),
                          ),
                        ),
                      ),
                    ),
                    // Alto fijo: la rodaja no cambia de tamaño entre números.
                    SizedBox(
                      height: 58,
                      child: Center(
                        child: Text(
                          '${item.word} — ${item.meaning}',
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            color: _cream,
                            shadows: _outline(_darker(color, 0.6), 1.4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _StoneButton(label: listenLabel, onTap: onListen),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Anillos concéntricos de tronco, muy suaves.
class _RingsPainter extends CustomPainter {
  const _RingsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _lighter(color, 0.3).withAlpha(70);

    final step = size.shortestSide * 0.11;
    for (var i = 1; i <= 4; i++) {
      final rect = (Offset.zero & size).deflate(step * i);
      if (rect.width <= 0 || rect.height <= 0) break;
      canvas.drawOval(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter old) => old.color != color;
}

/// Botón ESCUCHAR con aspecto de piedra.
class _StoneButton extends StatelessWidget {
  const _StoneButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF3F3F3A);

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFD6D6D2), Color(0xFF9B9B96)],
            ),
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: const Color(0xFF6E6E69), width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0xFF55554F), offset: Offset(0, 3)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.volume_up_rounded, color: ink, size: 22),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}