import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/word_search_controller.dart';
import '../../widgets/game_widgets.dart';

// Un color pastel por palabra encontrada.
const _foundColors = [
  Color(0xFFFFB3C1),
  Color(0xFFFFD6A5),
  Color(0xFFFDF08A),
  Color(0xFFB5F0A8),
  Color(0xFF9BF6FF),
  Color(0xFFA0C4FF),
  Color(0xFFBDB2FF),
  Color(0xFFFFC6FF),
  Color(0xFFB5EAD7),
  Color(0xFFE2CFC4),
];

const _ink = Color(0xFF3A2D6B);
const _gold = Color(0xFFFFC928);

class WordSearchView extends StatelessWidget {
  const WordSearchView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<WordSearchController>();
    final m = c.model;

    return GameScaffold(
      title: m.title,
      accent: const Color(0xFF2F8FE0),
      texts: m.texts,
      onBack: () => c.back(context),
      onHome: () => c.goHome(context),
      onClose: c.closeApp,
      onRestart: c.restart,
      result: c.result,
      stats: [
        GameStat(Icons.timer_rounded, c.timeText, const Color(0xFF8E5BD9)),
        GameStat(
          Icons.search_rounded,
          '${c.foundCount}/${c.total}',
          const Color(0xFF2EAD5B),
        ),
      ],
      body: LayoutBuilder(
        builder: (context, box) {
          final words = _WordChips(c: c);
          final side = _SidePanel(c: c);

          if (box.maxWidth >= 700) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: words),
                const SizedBox(width: 12),
                Expanded(flex: 6, child: _WordGrid(c: c)),
                const SizedBox(width: 12),
                Expanded(flex: 3, child: side),
              ],
            );
          }

          // Pantalla angosta: tablero arriba y palabras debajo.
          return Column(
            children: [
              Expanded(child: _WordGrid(c: c)),
              const SizedBox(height: 8),
              SizedBox(height: 92, child: words),
              const SizedBox(height: 6),
              side,
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tablero (se arrastra el dedo para seleccionar)
// ---------------------------------------------------------------------------

class _WordGrid extends StatelessWidget {
  const _WordGrid({required this.c});

  final WordSearchController c;

  int _cellAt(Offset p, double cell) {
    final n = c.size;
    final col = math.max(0, math.min(n - 1, (p.dx / cell).floor()));
    final row = math.max(0, math.min(n - 1, (p.dy / cell).floor()));
    return row * n + col;
  }

  @override
  Widget build(BuildContext context) {
    final n = c.size;

    return LayoutBuilder(
      builder: (context, box) {
        final side = math.min(box.maxWidth, box.maxHeight);

        return Center(
          child: Container(
            width: side,
            height: side,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(240),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFB9A7FF), width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, inner) {
                final cell = inner.maxWidth / n;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (d) =>
                      c.startSelection(_cellAt(d.localPosition, cell)),
                  onPanUpdate: (d) =>
                      c.updateSelection(_cellAt(d.localPosition, cell)),
                  onPanEnd: (_) => c.endSelection(),
                  onPanCancel: c.endSelection,
                  child: Column(
                    children: [
                      for (var r = 0; r < n; r++)
                        Expanded(
                          child: Row(
                            children: [
                              for (var col = 0; col < n; col++)
                                Expanded(
                                  child: _Cell(
                                    c: c,
                                    index: r * n + col,
                                    cell: cell,
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.c, required this.index, required this.cell});

  final WordSearchController c;
  final int index;
  final double cell;

  @override
  Widget build(BuildContext context) {
    final selected = c.isSelected(index);
    final hint = c.hintCell == index;
    final colorIndex = c.cellColorIndex(index);

    var bg = const Color(0xFFF3F0FF);
    var fg = _ink;
    if (colorIndex != null) {
      bg = _foundColors[colorIndex % _foundColors.length];
      fg = Colors.black87;
    }
    if (hint) bg = const Color(0xFFFFE08A);
    if (selected) {
      bg = _gold;
      fg = Colors.black87;
    }

    return AnimatedScale(
      scale: hint ? 1.18 : (selected ? 1.1 : 1.0),
      duration: const Duration(milliseconds: 120),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        margin: EdgeInsets.all(cell * 0.025),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(cell * 0.24),
          border: hint
              ? Border.all(color: const Color(0xFFFF8A00), width: 2)
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            c.letterAt(index),
            style: TextStyle(
              fontSize: cell * 0.7,
              fontWeight: FontWeight.w900,
              height: 1.0,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Lista de palabras y panel lateral
// ---------------------------------------------------------------------------

class _WordChips extends StatelessWidget {
  const _WordChips({required this.c});

  final WordSearchController c;

  @override
  Widget build(BuildContext context) {
    final m = c.model;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(215),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              m.wordsTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Color(0xFF7A5BD6),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final w in m.words)
                  _WordChip(
                    word: w,
                    colorIndex: c.foundColorIndex(w),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.word, required this.colorIndex});

  final String word;
  final int? colorIndex;

  @override
  Widget build(BuildContext context) {
    final found = colorIndex != null;
    final color =
        found ? _foundColors[colorIndex! % _foundColors.length] : Colors.white;

    return AnimatedScale(
      scale: found ? 1.0 : 0.97,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: found ? Colors.white : const Color(0xFFD9CCFF),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (found) ...[
              const Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: Colors.black54,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              word,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: found ? Colors.black54 : _ink,
                decoration: found ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mensaje (pista, acierto o error) y botón de pista.
class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.c});

  final WordSearchController c;

  @override
  Widget build(BuildContext context) {
    final msg = c.message;
    final good = c.messageGood;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Container(
            key: ValueKey(msg ?? 'instruction'),
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: msg == null
                  ? Colors.white.withAlpha(215)
                  : good
                      ? const Color(0xFFE3F9E5)
                      : const Color(0xFFFFEFD6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: msg == null
                    ? Colors.white
                    : good
                        ? const Color(0xFF2EAD5B)
                        : const Color(0xFFFF9A1F),
                width: 2.5,
              ),
            ),
            child: Text(
              msg ?? c.model.instruction,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        GameButton(
          label: c.model.hintLabel,
          icon: Icons.lightbulb_rounded,
          color: const Color(0xFF4DA6FF),
          onTap: c.hint,
        ),
      ],
    );
  }
}