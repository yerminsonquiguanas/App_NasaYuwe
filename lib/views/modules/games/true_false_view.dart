import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/true_false_controller.dart';
import '../../widgets/game_widgets.dart';

class TrueFalseView extends StatelessWidget {
  const TrueFalseView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TrueFalseController>();
    final m = c.model;

    return GameScaffold(
      title: m.title,
      accent: const Color(0xFFEE5A8A),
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
          final btnH = (box.maxHeight * 0.24).clamp(60.0, 110.0);
          final font = (btnH * 0.36).clamp(20.0, 36.0);

          return Column(
            children: [
              Expanded(child: _QuestionCard(c: c)),
              const SizedBox(height: 12),
              SizedBox(
                height: btnH,
                child: Row(
                  children: [
                    Expanded(
                      child: AnswerButton(
                        label: m.trueLabel,
                        icon: Icons.check_rounded,
                        color: const Color(0xFF3CC66B),
                        state: c.stateOf(true),
                        fontSize: font,
                        onTap: () => c.answer(true),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: AnswerButton(
                        label: m.falseLabel,
                        icon: Icons.close_rounded,
                        color: const Color(0xFFFF6B7A),
                        state: c.stateOf(false),
                        fontSize: font,
                        onTap: () => c.answer(false),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.c});

  final TrueFalseController c;

  @override
  Widget build(BuildContext context) {
    final s = c.current;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.92, end: 1).animate(anim),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(c.roundNumber),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s.nasa,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF3A2D6B),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE5FF),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              c.model.meansLabel,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF7A5BD6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '«${s.spanish}»',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 28,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFE0457B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: c.picked == null
                ? null
                : FeedbackPill(
                    good: c.isCorrect,
                    text: c.isCorrect
                        ? '¡Correcto!'
                        : 'Era ${s.answer ? 'verdadero' : 'falso'}',
                  ),
          ),
        ],
      ),
    );
  }
}