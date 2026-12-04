import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/games_controller.dart';
import '../../../models/games_model.dart';
import '../../widgets/game_widgets.dart';
import '../../widgets/widgets_toys.dart';

class GamesView extends StatefulWidget {
  const GamesView({super.key});

  @override
  State<GamesView> createState() => _GamesViewState();
}

class _GamesViewState extends State<GamesView> with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _bob;

  @override
  void initState() {
    super.initState();
    // Las tarjetas aparecen con rebote; los emojis flotan sin parar.
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _bob = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _enter.dispose();
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GamesController>();
    final m = c.model;

    Widget cardOf(int i) => Aparece(
          animacion: _enter,
          inicio: i * 0.15,
          child: _GameCard(
            game: m.games[i],
            playLabel: m.playLabel,
            bob: _bob,
            phase: i * 0.25,
            onTap: () => c.open(context, m.games[i]),
          ),
        );

    return GameScaffold(
      title: m.title,
      accent: const Color(0xFF8E5BD9),
      texts: m.texts,
      onBack: () => c.back(context),
      onHome: () => c.goHome(context),
      onClose: c.closeApp,
      body: LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth >= 600) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(child: cardOf(0)),
                            const SizedBox(width: 14),
                            Expanded(child: cardOf(1)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(child: cardOf(2)),
                            const SizedBox(width: 14),
                            Expanded(child: cardOf(3)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          // Pantalla angosta: lista vertical.
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: m.games.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => SizedBox(height: 120, child: cardOf(i)),
          );
        },
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.game,
    required this.playLabel,
    required this.bob,
    required this.phase,
    required this.onTap,
  });

  final GameInfo game;
  final String playLabel;
  final Animation<double> bob;
  final double phase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${game.title}. ${game.subtitle}',
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            final circle = math.min(h * 0.6, w * 0.3).clamp(54.0, 130.0);
            final titleSize = (h * 0.2).clamp(18.0, 32.0);
            final subSize = (h * 0.105).clamp(12.0, 17.0);

            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [game.color, game.colorEnd],
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: darken(game.colorEnd, 0.3),
                    offset: const Offset(0, 6),
                  ),
                  const BoxShadow(
                    color: Colors.black26,
                    blurRadius: 12,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Stack(
                  children: [
                    Positioned(
                      right: -w * 0.08,
                      bottom: -h * 0.35,
                      child: _Bubble(size: h * 0.9),
                    ),
                    Positioned(
                      left: -h * 0.2,
                      top: -h * 0.3,
                      child: _Bubble(size: h * 0.6),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: w * 0.05,
                          vertical: h * 0.08,
                        ),
                        child: Row(
                          children: [
                            AnimatedBuilder(
                              animation: bob,
                              child: _EmojiBubble(
                                emoji: game.emoji,
                                size: circle,
                              ),
                              builder: (context, child) => Transform.translate(
                                offset: Offset(
                                  0,
                                  math.sin((bob.value + phase) * 2 * math.pi) * 5,
                                ),
                                child: child,
                              ),
                            ),
                            SizedBox(width: w * 0.04),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      game.title,
                                      style: TextStyle(
                                        fontSize: titleSize,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        shadows: outlineShadows(
                                          darken(game.colorEnd, 0.5),
                                          1.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      game.subtitle,
                                      style: TextStyle(
                                        fontSize: subSize,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        shadows: outlineShadows(
                                          darken(game.colorEnd, 0.5),
                                          1,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: h * 0.06),
                                    _PlayPill(
                                      label: playLabel,
                                      color: game.colorEnd,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withAlpha(36),
      ),
    );
  }
}

class _EmojiBubble extends StatelessWidget {
  const _EmojiBubble({required this.emoji, required this.size});

  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.all(size * 0.12),
          child: Text(emoji, style: TextStyle(fontSize: size * 0.58)),
        ),
      ),
    );
  }
}

class _PlayPill extends StatelessWidget {
  const _PlayPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.play_arrow_rounded, color: darken(color, 0.1), size: 22),
          const SizedBox(width: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: darken(color, 0.15),
            ),
          ),
        ],
      ),
    );
  }
}