import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/products_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../models/products_model.dart';
import '../../widgets/module_header.dart' show mostrarDialogoSalir;
import '../../widgets/widgets_toys.dart';

// Paleta de colores
const _cream = Color(0xFFFBF1D8);
const _creamEdge = Color(0xFFEAD9AF);
const _orange = Color(0xFFF57C00); // Color principal para productos
const _orangeLight = Color(0xFFFFB74D);
const _orangeDark = Color(0xFFE65100);
const _gray = Color(0xFF8A8478);
const _grayLight = Color(0xFFB0AA9D);
const _grayDark = Color(0xFF5E5A50);
const _meaningInk = Color(0xFF6B665B);

// Botones del encabezado
const _btnGreen = Color(0xFF4CB043);
const _btnOrange = Color(0xFFF5922B);
const _btnRed = Color(0xFFE5484D);

// Un color por producto para los puntos de avance.
const _dotColors = [
  Color(0xFFF57C00),
  Color(0xFF4CAF50),
  Color(0xFFE5484D),
  Color(0xFF2F7FD8),
  Color(0xFFF2B705),
  Color(0xFF8E4FC9),
  Color(0xFF1EA7A0),
  Color(0xFFE8478B),
  Color(0xFF7CB518),
  Color(0xFFB5651D),
  Color(0xFF00A8CC),
  Color(0xFFD81B60),
];

// Cómo se ajusta la imagen dentro del marco:
//   contain → se ve completa (puede quedar una franja blanca a los lados)
//   cover   → llena todo el marco (recorta un poco los bordes)
const _imageFit = BoxFit.contain;

/// Contorno alrededor del texto para que se lea sobre cualquier color.
List<Shadow> _outline(Color c, [double d = 1.2]) => [
      Shadow(color: c, offset: Offset(-d, -d)),
      Shadow(color: c, offset: Offset(d, -d)),
      Shadow(color: c, offset: Offset(-d, d)),
      Shadow(color: c, offset: Offset(d, d)),
    ];

class ProductsView extends StatelessWidget {
  const ProductsView({super.key});

  Future<void> _confirmExit(ProductsController c, BuildContext context) async {
    final exit = await mostrarDialogoSalir(context, c.model.common);
    if (exit) await c.closeApp();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ProductsController>();

    return Scaffold(
      backgroundColor: const Color(0xFFA8DCF5),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundPlants, // Reutilizamos el fondo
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
                final titleSize = (h * 0.06).clamp(18.0, 34.0);
                final navH = (h * 0.095).clamp(40.0, 58.0);
                final gap = (h * 0.02).clamp(4.0, 14.0);

                return Padding(
                  padding: EdgeInsets.all(margin),
                  child: Column(
                    children: [
                      _Header(
                        c: c,
                        button: button,
                        titleSize: titleSize,
                        onClose: () => _confirmExit(c, context),
                      ),
                      SizedBox(height: gap),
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
          colors: [
            Color(0xFFA8DCF5),
            Color(0xFFD8F0FA),
            Color(0xFF9ED36A),
            Color(0xFF6FB343),
          ],
          stops: [0, 0.45, 0.6, 1],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Encabezado: botones, letrero de mercado y puntos de avance
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({
    required this.c,
    required this.button,
    required this.titleSize,
    required this.onClose,
  });

  final ProductsController c;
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
                  child: _MarketSign(text: model.title, fontSize: titleSize),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _Dots(
                    count: model.total,
                    current: c.index,
                    onTap: c.goTo,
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

/// Letrero de mercado: toldo de rayas sobre una tabla de madera.
class _MarketSign extends StatelessWidget {
  const _MarketSign({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final awningH = fontSize * 0.85;
    final overhang = fontSize * 0.45;
    final leaf = fontSize * 0.85;
    const leafColor = Color(0xFF4CAF50);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Tabla de madera (deja sitio arriba para el toldo).
        Padding(
          padding: EdgeInsets.only(top: awningH * 0.7),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE3A867), Color(0xFFA8692F)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF5A3414), width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 8,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            // Filo interior claro, como el borde de una tabla pulida.
            child: Container(
              padding: EdgeInsets.fromLTRB(
                fontSize * 1.5,
                awningH * 0.42,
                fontSize * 1.5,
                fontSize * 0.2,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x66FFFFFF), width: 1.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFFFFF176),
                  shadows: [
                    ..._outline(const Color(0xFF3E1A00), 2.0),
                    const Shadow(
                      color: Colors.black38,
                      blurRadius: 4,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Toldo: sobresale un poco por los lados, como uno de verdad.
        Positioned(
          left: -overhang,
          right: -overhang,
          top: 0,
          height: awningH,
          child: const CustomPaint(painter: _AwningPainter()),
        ),

        // Hojitas en las esquinas de abajo.
        Positioned(
          left: -leaf * 0.35,
          bottom: -leaf * 0.3,
          child: Transform.rotate(
            angle: -0.9,
            child: Icon(Icons.eco_rounded, size: leaf, color: leafColor),
          ),
        ),
        Positioned(
          right: -leaf * 0.35,
          bottom: -leaf * 0.3,
          child: Transform.rotate(
            angle: 0.9,
            child: Icon(Icons.eco_rounded, size: leaf, color: leafColor),
          ),
        ),
      ],
    );
  }
}

/// Toldo de rayas naranja y crema con borde festoneado (sin imágenes).
class _AwningPainter extends CustomPainter {
  const _AwningPainter();

  static const _a = Color(0xFFF57C00);
  static const _b = Color(0xFFFFF3D6);
  static const _edge = Color(0xFF8A4B12);

  @override
  void paint(Canvas canvas, Size size) {
    // Cantidad impar de rayas: ambos extremos quedan del mismo color.
    var n = (size.width / (size.height * 0.9)).round();
    if (n < 5) n = 5;
    if (n.isEven) n++;

    final sw = size.width / n;
    final r = sw / 2;
    final bodyH = size.height - r;

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..color = _edge;

    for (var i = 0; i < n; i++) {
      final x = i * sw;
      final path = Path()
        ..moveTo(x, 0)
        ..lineTo(x + sw, 0)
        ..lineTo(x + sw, bodyH)
        ..arcToPoint(
          Offset(x, bodyH),
          radius: Radius.circular(r),
          clockwise: true,
        )
        ..close();

      canvas.drawShadow(path, Colors.black87, 3, false);
      canvas.drawPath(path, Paint()..color = i.isEven ? _a : _b);
      canvas.drawPath(path, outline);
    }

    // Barra superior del toldo.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height * 0.16),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF6B3A12),
    );
  }

  @override
  bool shouldRepaint(covariant _AwningPainter old) => false;
}

/// Un punto de color por producto; el actual es más largo y brilla.
class _Dots extends StatelessWidget {
  const _Dots({
    required this.count,
    required this.current,
    required this.onTap,
  });

  final int count;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(190),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: i == current ? 24 : 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: _dotColors[i % _dotColors.length]
                        .withAlpha(i == current ? 255 : 150),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: i == current ? Colors.white : Colors.white54,
                      width: i == current ? 2 : 1,
                    ),
                    boxShadow: i == current
                        ? [
                            BoxShadow(
                              color: _dotColors[i % _dotColors.length],
                              blurRadius: 6,
                            ),
                          ]
                        : null,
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
// Escenario: ficha del emoji · imagen · tarjeta de la palabra
// ---------------------------------------------------------------------------

class _Stage extends StatelessWidget {
  const _Stage({required this.c});

  final ProductsController c;

  @override
  Widget build(BuildContext context) {
    final product = c.current;

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final scale = (h / 400).clamp(0.6, 1.3);
        final gap = (w * 0.02).clamp(8.0, 24.0);

        final frame = AspectRatio(aspectRatio: 1.7, child: _PictureFrame(c: c));
        final info = _InfoCard(
          product: product,
          scale: scale,
          listenLabel: c.model.listenLabel,
          onListen: c.playCurrent,
        );

        if (w >= 700) {
          final tile = (h * 0.24).clamp(60.0, 120.0);
          final infoW = (w * 0.24).clamp(200.0, 300.0);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: tile,
                child: Center(
                  child: _EmojiTile(
                    emoji: product.emoji,
                    size: tile,
                    onTap: c.playCurrent,
                  ),
                ),
              ),
              SizedBox(width: gap),
              Expanded(child: Center(child: frame)),
              SizedBox(width: gap),
              SizedBox(width: infoW, child: Center(child: info)),
            ],
          );
        }

        // Pantalla angosta: la tarjeta pasa debajo de la imagen.
        return Column(
          children: [
            Expanded(child: Center(child: frame)),
            SizedBox(height: gap),
            Row(
              children: [
                _EmojiTile(emoji: product.emoji, size: 64, onTap: c.playCurrent),
                SizedBox(width: gap),
                Expanded(child: info),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Marco crema con la imagen del producto. Al tocarla suena la palabra, y
/// deslizar con el dedo cambia de producto.
class _PictureFrame extends StatelessWidget {
  const _PictureFrame({required this.c});

  final ProductsController c;

  @override
  Widget build(BuildContext context) {
    final product = c.current;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v < -300) {
          c.next();
        } else if (v > 300) {
          c.previous();
        }
      },
      child: Semantics(
        button: true,
        label: '${product.meaning}, ${product.word}',
        excludeSemantics: true,
        child: Presionable(
          onTap: c.playCurrent,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _cream,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: _creamEdge, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 10,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: LayoutBuilder(
                builder: (context, box) {
                  final badge = (box.maxHeight * 0.12).clamp(24.0, 36.0);

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // Blanco puro: se funde con el fondo blanco de las imágenes.
                      const ColoredBox(color: Colors.white),

                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        // SizedBox.expand es lo que hace que la imagen ocupe
                        // todo el marco en lugar de quedarse en su tamaño.
                        child: SizedBox.expand(
                          key: ValueKey(product.id),
                          child: Image.asset(
                            product.image,
                            fit: _imageFit,
                            cacheWidth: box.maxWidth.isFinite
                                ? (box.maxWidth * dpr).round()
                                : null,
                            errorBuilder: (_, __, ___) =>
                                _ImagePlaceholder(emoji: product.emoji),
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
                            color: _orange,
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
    );
  }
}

/// Ilustración de respaldo: el emoji sobre cielo y pasto.
class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFCDEFFC), Color(0xFFB6E08A)],
          stops: [0.55, 0.55],
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(emoji, style: const TextStyle(fontSize: 160)),
      ),
    );
  }
}

/// Ficha crema con el emoji del producto.
class _EmojiTile extends StatelessWidget {
  const _EmojiTile({
    required this.emoji,
    required this.size,
    required this.onTap,
  });

  final String emoji;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Presionable(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _cream,
            borderRadius: BorderRadius.circular(size * 0.26),
            border: Border.all(color: _creamEdge, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 6,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(size * 0.14),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(emoji, style: TextStyle(fontSize: size * 0.55)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta con la palabra en Kwe'sx Yuwe, su significado y ESCUCHAR.
class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.product,
    required this.scale,
    required this.listenLabel,
    required this.onListen,
  });

  final Product product;
  final double scale;
  final String listenLabel;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16 * scale, 18 * scale, 16 * scale, 18 * scale),
      decoration: BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _creamEdge, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 10, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Column(
              key: ValueKey(product.id),
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    product.word,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 46 * scale,
                      fontWeight: FontWeight.w900,
                      color: _orange,
                    ),
                  ),
                ),
                SizedBox(height: 4 * scale),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    product.meaning,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 24 * scale,
                      fontWeight: FontWeight.w800,
                      color: _meaningInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16 * scale),
          _ListenButton(label: listenLabel, height: 50 * scale, onTap: onListen),
        ],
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
        child: Container(
          height: height,
          width: double.infinity,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: height * 0.3),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_orangeLight, _orange],
            ),
            borderRadius: BorderRadius.circular(height / 2),
            border: Border.all(color: const Color(0xFFFFE0B2), width: 2.5),
            boxShadow: const [
              BoxShadow(color: _orangeDark, offset: Offset(0, 3)),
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
                SizedBox(width: height * 0.12),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: height * 0.38,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    shadows: _outline(_orangeDark, 1),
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

// ---------------------------------------------------------------------------
// Barra inferior: ANTERIOR · 1 / 12 · SIGUIENTE
// ---------------------------------------------------------------------------

class _NavBar extends StatelessWidget {
  const _NavBar({required this.c, required this.height});

  final ProductsController c;
  final double height;

  @override
  Widget build(BuildContext context) {
    final model = c.model;

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: _NavButton(
            label: model.previousLabel,
            icon: Icons.arrow_left_rounded,
            iconFirst: true,
            enabled: c.hasPrevious,
            top: _grayLight,
            bottom: _gray,
            edge: _grayDark,
            height: height,
            onTap: c.previous,
          ),
        ),
        Expanded(
          flex: 3,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: height * 0.5,
                  vertical: height * 0.14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xB32F3B33),
                  borderRadius: BorderRadius.circular(height * 0.4),
                  border: Border.all(color: Colors.white24, width: 1.5),
                ),
                child: Text(
                  '${c.index + 1} / ${c.total}',
                  style: TextStyle(
                    fontSize: (height * 0.4).clamp(14.0, 22.0),
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: _NavButton(
            label: model.nextLabel,
            icon: Icons.arrow_right_rounded,
            iconFirst: false,
            enabled: c.hasNext,
            top: _orangeLight,
            bottom: _orange,
            edge: _orangeDark,
            height: height,
            onTap: c.next,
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
    required this.top,
    required this.bottom,
    required this.edge,
    required this.height,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool iconFirst;
  final bool enabled;
  final Color top;
  final Color bottom;
  final Color edge;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fontSize = (height * 0.38).clamp(13.0, 22.0);

    final content = [
      if (iconFirst) Icon(icon, color: Colors.white, size: fontSize * 1.7),
      Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          shadows: _outline(edge, 1),
        ),
      ),
      if (!iconFirst) Icon(icon, color: Colors.white, size: fontSize * 1.7),
    ];

    final button = AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: enabled ? 1 : 0.5,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, bottom],
          ),
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(color: _cream, width: 3),
          boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 4))],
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