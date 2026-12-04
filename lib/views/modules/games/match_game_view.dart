import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/match_game_controller.dart';
import '../../../models/game_model_common.dart';
import '../../widgets/game_widgets.dart';
import '../../widgets/widgets_toys.dart';

// NUEVA PALETA DE COLORES MÁS VIBRANTE
const _gold = Color(0xFFFFC928);
const _cyan = Color(0xFF26C6DA); // Azul cian brillante para Nasa Yuwe
const _coral = Color(0xFFFF7043); // Coral/Durazno para Español

class MatchGameView extends StatelessWidget {
  const MatchGameView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<MatchGameController>();
    final m = c.model;

    return GameScaffold(
      title: m.title,
      accent: const Color(0xFFFF9A1F),
      texts: m.texts,
      onBack: () => c.back(context),
      onHome: () => c.goHome(context),
      onClose: c.closeApp,
      onRestart: c.restart,
      result: c.result,
      stats: [
        GameStat(
          Icons.link_rounded,
          'Parejas ${c.matchedCount}/${c.pairCount}',
          const Color(0xFF2F8FE0),
        ),
        GameStat(
          Icons.close_rounded,
          'Errores ${c.mistakes}',
          const Color(0xFFE5484D),
        ),
      ],
      body: Row(
        children: [
          Expanded(
            child: _Panel(
              title: m.nasaTitle,
              color: _cyan, // <-- Nuevo color
              labels: c.leftLabels,
              stateOf: c.stateOfLeft,
              onTap: c.tapLeft,
              wrongTick: c.wrongTick,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _Panel(
              title: m.spanishTitle,
              color: _coral, // <-- Nuevo color
              labels: c.rightLabels,
              stateOf: c.stateOfRight,
              onTap: c.tapRight,
              wrongTick: c.wrongTick,
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.color,
    required this.labels,
    required this.stateOf,
    required this.onTap,
    required this.wrongTick,
  });

  final String title;
  final Color color;
  final List<String> labels;
  final TileState Function(int) stateOf;
  final ValueChanged<int> onTap;
  final int wrongTick;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 5),
          decoration: BoxDecoration(
            // Degradado para la cabecera de la columna
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [lighten(color, 0.2), color],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(color: darken(color, 0.3), offset: const Offset(0, 3)),
            ],
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: outlineShadows(darken(color, 0.45), 1),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              const gap = 8.0;
              final cols = box.maxWidth >= 300 ? 2 : 1;
              final rows = (labels.length / cols).ceil();
              final tileW = (box.maxWidth - 8 - gap * (cols - 1)) / cols;
              final fitH = (box.maxHeight - 12 - gap * (rows - 1)) / rows;
              final fits = fitH >= 44;
              final tileH = fitH.clamp(44.0, 86.0);

              return Center(
                child: SingleChildScrollView(
                  physics: fits
                      ? const NeverScrollableScrollPhysics()
                      : const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                  child: Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    alignment: WrapAlignment.center,
                    children: [
                      for (var i = 0; i < labels.length; i++)
                        SizedBox(
                          width: tileW,
                          height: tileH,
                          child: _MatchTile(
                            label: labels[i],
                            state: stateOf(i),
                            color: color,
                            shakeTrigger:
                                stateOf(i) == TileState.wrong ? wrongTick : 0,
                            onTap: () => onTap(i),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.label,
    required this.state,
    required this.color,
    required this.shakeTrigger,
    required this.onTap,
  });

  final String label;
  final TileState state;
  final Color color;
  final int shakeTrigger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final base = switch (state) {
      TileState.matched => const Color(0xFF3CC66B),
      TileState.wrong => const Color(0xFFE5484D),
      _ => color,
    };
    final selected = state == TileState.selected;

    return ShakeOnChange(
      trigger: shakeTrigger,
      child: AnimatedScale(
        scale: selected ? 1.06 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          excludeSemantics: true,
          child: Presionable(
            onTap: state == TileState.matched ? () {} : onTap,
            child: LayoutBuilder(
              builder: (context, box) {
                final font = (box.maxHeight * 0.38).clamp(14.0, 26.0);

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    // Degradado más pronunciado para dar efecto de relieve (3D)
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        lighten(base, 0.3), // Brillo arriba
                        base,               // Color base
                        darken(base, 0.1),  // Sombra sutil abajo
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected ? _gold : Colors.white,
                      width: selected ? 4 : 3,
                    ),
                    boxShadow: [
                      if (selected)
                        BoxShadow(
                          color: base.withAlpha(200),
                          blurRadius: 14,
                          spreadRadius: 2,
                        )
                      else
                        BoxShadow(
                          color: darken(base, 0.4),
                          offset: const Offset(0, 4),
                          blurRadius: 0,
                        ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (state == TileState.matched) ...[
                          Icon(
                            Icons.check_circle_rounded,
                            color: Colors.white,
                            size: font * 1.1,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: font,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            shadows: outlineShadows(darken(base, 0.45), 1.2),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}