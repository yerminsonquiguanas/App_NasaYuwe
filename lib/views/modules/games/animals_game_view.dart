import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/animales_game_controller.dart';
import '../../widgets/game_widgets.dart';

const _optionColors = [
  Color(0xFF4DB8FF),
  Color(0xFFFFA63D),
  Color(0xFFB07CFF),
];

class AnimalsGameView extends StatelessWidget {
  const AnimalsGameView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AnimalsGameController>();
    final m = c.model;

    return GameScaffold(
      title: m.title,
      accent: const Color(0xFF2EAD5B),
      texts: m.texts,
      onBack: () => c.back(context),
      onHome: () => c.goHome(context),
      onClose: c.closeApp,
      onRestart: c.restart,
      result: c.result,
      stats: [
        GameStat(
          Icons.flag_rounded,
          'Ronda ${c.roundNumber}/${c.total}',
          const Color(0xFF2F8FE0),
        ),
        GameStat(
          Icons.star_rounded,
          'Aciertos ${c.score}',
          const Color(0xFFF5A300),
        ),
      ],
      body: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 640;
          final font = wide ? (box.maxHeight * 0.1).clamp(20.0, 34.0) : 22.0;

          Widget option(int i) => AnswerButton(
                label: c.options[i],
                color: _optionColors[i % _optionColors.length],
                state: c.stateOf(c.options[i]),
                fontSize: font,
                onTap: () => c.answer(c.options[i]),
              );

          final optionList = [
            for (var i = 0; i < c.options.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              Expanded(child: option(i)),
            ],
          ];

          if (wide) {
            return Row(
              children: [
                Expanded(flex: 5, child: _AnimalFrame(c: c)),
                const SizedBox(width: 16),
                Expanded(flex: 4, child: Column(children: optionList)),
              ],
            );
          }

          return Column(
            children: [
              Expanded(child: _AnimalFrame(c: c)),
              const SizedBox(height: 10),
              SizedBox(height: 3 * 58.0 + 24, child: Column(children: optionList)),
            ],
          );
        },
      ),
    );
  }
}

/// Marco crema con la imagen del animal y el mensaje de correcto/incorrecto.
class _AnimalFrame extends StatelessWidget {
  const _AnimalFrame({required this.c});

  final AnimalsGameController c;

  @override
  Widget build(BuildContext context) {
    final animal = c.current;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Colors.white),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: SizedBox.expand(
                  key: ValueKey(animal.id),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Image.asset(
                      animal.image,
                      fit: BoxFit.contain,
                      cacheWidth: box.maxWidth.isFinite
                          ? (box.maxWidth * dpr).round()
                          : null,
                      errorBuilder: (_, __, ___) => Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            animal.emoji,
                            style: const TextStyle(fontSize: 120),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (c.picked != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 10,
                  child: Center(
                    child: FeedbackPill(
                      good: c.isCorrect,
                      text: c.isCorrect ? '¡Correcto!' : 'Era: ${animal.name}',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}