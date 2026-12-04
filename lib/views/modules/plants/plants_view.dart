import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/plants_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../models/plants_model.dart';
import '../../widgets/module_header.dart' show mostrarDialogoSalir;
import '../../widgets/widgets_toys.dart';

// Paleta de colores para el tema de plantas
const _cream = Color(0xFFFBF1D8);
const _creamEdge = Color(0xFFEAD9AF);
const _green = Color(0xFF4CAF50); // Verde principal
const _greenLight = Color(0xFF81C784);
const _greenDark = Color(0xFF2E7D32);
const _gray = Color(0xFF8A8478);
const _grayLight = Color(0xFFB0AA9D);
const _grayDark = Color(0xFF5E5A50);
const _meaningInk = Color(0xFF6B665B);
const _woodLight = Color.fromARGB(255, 41, 107, 3);
const _woodMid = Color.fromARGB(255, 15, 214, 8);
const _woodDark = Color(0xFF4F2D14);

// Botones del encabezado
const _btnGreen = Color(0xFF4CB043);
const _btnOrange = Color(0xFFF5922B);
const _btnRed = Color(0xFFE5484D);

List<Shadow> _outline(Color c, [double d = 1.2]) => [
      Shadow(color: c, offset: Offset(-d, -d)),
      Shadow(color: c, offset: Offset(d, -d)),
      Shadow(color: c, offset: Offset(-d, d)),
      Shadow(color: c, offset: Offset(d, d)),
    ];

class PlantsView extends StatelessWidget {
  const PlantsView({super.key});

  Future<void> _confirmExit(PlantsController c, BuildContext context) async {
    final exit = await mostrarDialogoSalir(context, c.model.common);
    if (exit) await c.closeApp();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PlantsController>();

    return Scaffold(
      backgroundColor: const Color(0xFFA8DCF5),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundPlants, // Fondo de la selva para el módulo de plantas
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
// Encabezado Rediseñado
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({
    required this.c,
    required this.button,
    required this.titleSize,
    required this.onClose,
  });

  final PlantsController c;
  final double button;
  final double titleSize;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final model = c.model;
    final gap = button * 0.2;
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
                  // Letrero de madera con flores
                  child: _FloralWoodSign(text: model.title, fontSize: titleSize),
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

/// Letrero de madera con flores decorativas a los lados.
class _FloralWoodSign extends StatelessWidget {
  const _FloralWoodSign({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final flowerSize = fontSize * 0.9;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // El letrero de madera
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: fontSize * 1.8, // Más espacio para las flores
            vertical: fontSize * 0.25,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_woodLight, _woodMid],
            ),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: _woodDark, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 8,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: const Color(0xFFFFD84D),
              shadows: _outline(_woodDark, 1.5),
            ),
          ),
        ),
        // Flores decorativas
        Positioned(
          left: -flowerSize * 0.3,
          child: _FlowerIcon(size: flowerSize, color: Colors.pinkAccent),
        ),
        Positioned(
          right: -flowerSize * 0.3,
          child: _FlowerIcon(size: flowerSize, color: Colors.blueAccent),
        ),
      ],
    );
  }
}

class _FlowerIcon extends StatelessWidget {
  final double size;
  final Color color;

  const _FlowerIcon({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
      padding: EdgeInsets.all(size * 0.1),
      child: Icon(Icons.local_florist_rounded, size: size, color: color),
    );
  }
}

/// Puntos de avance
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
    return Row(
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
                  color: i == current ? Colors.white : Colors.white.withAlpha(120),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: Colors.white70, width: 1),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 2),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Escenario y Tarjetas
// ---------------------------------------------------------------------------

class _Stage extends StatelessWidget {
  const _Stage({required this.c});

  final PlantsController c;

  @override
  Widget build(BuildContext context) {
    final plant = c.current;

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final scale = (h / 400).clamp(0.6, 1.3);
        final gap = (w * 0.02).clamp(8.0, 24.0);

        final frame = AspectRatio(aspectRatio: 1.55, child: _PictureFrame(c: c));
        final info = _InfoCard(
          plant: plant,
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
                    emoji: plant.emoji,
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

        return Column(
          children: [
            Expanded(child: Center(child: frame)),
            SizedBox(height: gap),
            Row(
              children: [
                _EmojiTile(emoji: plant.emoji, size: 64, onTap: c.playCurrent),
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

class _PictureFrame extends StatelessWidget {
  const _PictureFrame({required this.c});

  final PlantsController c;

  @override
  Widget build(BuildContext context) {
    final plant = c.current;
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
        label: '${plant.meaning}, ${plant.word}',
        excludeSemantics: true,
        child: Presionable(
          onTap: c.playCurrent,
          child: Container(
            padding: const EdgeInsets.all(10),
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
              borderRadius: BorderRadius.circular(22),
              child: LayoutBuilder(
                builder: (context, box) {
                  final badge = (box.maxHeight * 0.14).clamp(28.0, 46.0);

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // Fondo suave para las imágenes con transparencia o verticales
                      Container(
                        color: const Color(0xFFF3EAD3), // Un tono crema un poco más oscuro
                      ),
                      // La imagen ahora se ajusta para verse completa (contain)
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0), // Un pequeño margen interno
                          child: Image.asset(
                            plant.image,
                            key: ValueKey(plant.id),
                            fit: BoxFit.contain, // <-- AQUÍ ESTÁ LA MAGIA: No recorta
                            cacheWidth: box.maxWidth.isFinite
                                ? (box.maxWidth * dpr).round()
                                : null,
                            errorBuilder: (_, __, ___) =>
                                _ImagePlaceholder(emoji: plant.emoji),
                          ),
                        ),
                      ),
                      // Botón de audio flotante
                      Positioned(
                        right: 10,
                        bottom: 10,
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
    );
  }
}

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

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.plant,
    required this.scale,
    required this.listenLabel,
    required this.onListen,
  });

  final Plant plant;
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
              key: ValueKey(plant.id),
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    plant.word,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 46 * scale, // Un poco más pequeño por nombres largos
                      fontWeight: FontWeight.w900,
                      color: _green,
                    ),
                  ),
                ),
                SizedBox(height: 4 * scale),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    plant.meaning,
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
              colors: [_greenLight, _green],
            ),
            borderRadius: BorderRadius.circular(height / 2),
            border: Border.all(color: const Color(0xFFCDEFA8), width: 2.5),
            boxShadow: const [
              BoxShadow(color: _greenDark, offset: Offset(0, 3)),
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
                    shadows: _outline(_greenDark, 1),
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
// Barra inferior
// ---------------------------------------------------------------------------

class _NavBar extends StatelessWidget {
  const _NavBar({required this.c, required this.height});

  final PlantsController c;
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
            top: _greenLight,
            bottom: _green,
            edge: _greenDark,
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