import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../models/game_model_common.dart';
import 'module_header.dart' show mostrarDialogoSalir;
import 'widgets_toys.dart';

Color darken(Color c, [double t = 0.3]) => Color.lerp(c, Colors.black, t)!;
Color lighten(Color c, [double t = 0.25]) => Color.lerp(c, Colors.white, t)!;

/// Contorno alrededor del texto para que se lea sobre cualquier color.
List<Shadow> outlineShadows(Color c, [double d = 1.2]) => [
      Shadow(color: c, offset: Offset(-d, -d)),
      Shadow(color: c, offset: Offset(d, -d)),
      Shadow(color: c, offset: Offset(-d, d)),
      Shadow(color: c, offset: Offset(d, d)),
    ];

const _btnGreen = Color(0xFF4CB043);
const _btnOrange = Color(0xFFF5922B);
const _btnRed = Color(0xFFE5484D);
const _btnCyan = Color(0xFF18B6D6);
const _gold = Color(0xFFFFC928);

/// Un dato corto que se muestra bajo el título (Ronda, Aciertos, Tiempo...).
class GameStat {
  const GameStat(this.icon, this.text, this.color);

  final IconData icon;
  final String text;
  final Color color;
}

// ---------------------------------------------------------------------------
// Estructura común de todas las pantallas de juegos
// ---------------------------------------------------------------------------

class GameScaffold extends StatelessWidget {
  const GameScaffold({
    super.key,
    required this.title,
    required this.accent,
    required this.texts,
    required this.onBack,
    required this.onHome,
    required this.onClose,
    required this.body,
    this.onRestart,
    this.stats = const [],
    this.result,
  });

  final String title;
  final Color accent;
  final GameTexts texts;
  final VoidCallback onBack;
  final VoidCallback onHome;
  final Future<void> Function() onClose;
  final Widget body;

  /// Si es null, no se muestra el botón de reiniciar.
  final VoidCallback? onRestart;
  final List<GameStat> stats;

  /// Si no es null, se muestra la pantalla de resultados encima del juego.
  final GameResult? result;

  Future<void> _confirmExit(BuildContext context) async {
    final exit = await mostrarDialogoSalir(context, texts.common);
    if (exit) await onClose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFC9EEFF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundGames,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const GameBackground(),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final h = box.maxHeight;
                final w = box.maxWidth;
                final margin = (w * 0.02).clamp(8.0, 24.0);
                final button = (h * 0.13).clamp(40.0, 56.0);
                final titleSize = (h * 0.055).clamp(16.0, 28.0);
                final gap = (h * 0.015).clamp(4.0, 12.0);

                return Padding(
                  padding: EdgeInsets.all(margin),
                  child: Column(
                    children: [
                      _GameHeader(
                        title: title,
                        accent: accent,
                        texts: texts,
                        stats: stats,
                        button: button,
                        titleSize: titleSize,
                        onBack: onBack,
                        onHome: onHome,
                        onRestart: onRestart,
                        onClose: () => _confirmExit(context),
                      ),
                      SizedBox(height: gap),
                      Expanded(child: body),
                    ],
                  ),
                );
              },
            ),
          ),
          if (result != null && onRestart != null)
            Positioned.fill(
              child: ResultOverlay(
                result: result!,
                texts: texts,
                onPlayAgain: onRestart!,
                onExit: onBack,
              ),
            ),
        ],
      ),
    );
  }
}

/// Fondo pastel con confeti y destellos, dibujado por código.
class GameBackground extends StatelessWidget {
  const GameBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFC9EEFF), Color(0xFFE9DDFF), Color(0xFFFFE1F0)],
        ),
      ),
      child: CustomPaint(painter: _BackgroundPainter(), size: Size.infinite),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter();

  static const _colors = [
    Color(0x55FFD84D),
    Color(0x55FF8FB8),
    Color(0x5566E0C4),
    Color(0x558EC5FF),
    Color(0x66FFFFFF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Posiciones fijas (sin azar): el fondo siempre se ve igual.
    for (var i = 0; i < 34; i++) {
      final x = ((i * 37) % 100) / 100 * size.width;
      final y = ((i * 53 + 11) % 100) / 100 * size.height;
      final r = 5.0 + (i % 4) * 4;
      canvas.drawCircle(Offset(x, y), r, Paint()..color = _colors[i % 5]);
    }

    final star = Paint()..color = const Color(0xCCFFFFFF);
    for (var i = 0; i < 12; i++) {
      final x = ((i * 61 + 7) % 100) / 100 * size.width;
      final y = ((i * 29 + 3) % 100) / 100 * size.height;
      final r = 4.0 + (i % 3) * 2;
      final path = Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x, y, x + r, y)
        ..quadraticBezierTo(x, y, x, y + r)
        ..quadraticBezierTo(x, y, x - r, y)
        ..quadraticBezierTo(x, y, x, y - r)
        ..close();
      canvas.drawPath(path, star);
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter old) => false;
}

class _GameHeader extends StatelessWidget {
  const _GameHeader({
    required this.title,
    required this.accent,
    required this.texts,
    required this.stats,
    required this.button,
    required this.titleSize,
    required this.onBack,
    required this.onHome,
    required this.onRestart,
    required this.onClose,
  });

  final String title;
  final Color accent;
  final GameTexts texts;
  final List<GameStat> stats;
  final double button;
  final double titleSize;
  final VoidCallback onBack;
  final VoidCallback onHome;
  final VoidCallback? onRestart;
  final VoidCallback onClose;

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
              BotonCuadrado(
                icono: Icons.arrow_back_rounded,
                color: _btnGreen,
                etiqueta: texts.backLabel,
                size: button,
                onTap: onBack,
              ),
              SizedBox(width: gap),
              BotonCuadrado(
                icono: Icons.home_rounded,
                color: _btnOrange,
                etiqueta: texts.homeLabel,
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
                  child: _GameSign(text: title, color: accent, fontSize: titleSize),
                ),
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < stats.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          _StatPill(stat: stats[i]),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        SizedBox(
          width: side,
          child: Align(
            alignment: Alignment.topRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onRestart != null) ...[
                  BotonCuadrado(
                    icono: Icons.refresh_rounded,
                    color: _btnCyan,
                    etiqueta: texts.restartLabel,
                    size: button,
                    onTap: onRestart!,
                  ),
                  SizedBox(width: gap),
                ],
                BotonCuadrado(
                  icono: Icons.close_rounded,
                  color: _btnRed,
                  etiqueta: texts.closeLabel,
                  size: button,
                  onTap: onClose,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GameSign extends StatelessWidget {
  const _GameSign({
    required this.text,
    required this.color,
    required this.fontSize,
  });

  final String text;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 1.2,
        vertical: fontSize * 0.28,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [lighten(color, 0.2), color],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(color: darken(color, 0.35), offset: const Offset(0, 4)),
          const BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, color: _gold, size: fontSize),
          SizedBox(width: fontSize * 0.4),
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: outlineShadows(darken(color, 0.45), 1.5),
            ),
          ),
          SizedBox(width: fontSize * 0.4),
          Icon(Icons.star_rounded, color: _gold, size: fontSize),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.stat});

  final GameStat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(230),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(stat.icon, size: 18, color: stat.color),
          const SizedBox(width: 4),
          Text(
            stat.text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: darken(stat.color, 0.35),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Botón de juego (pastilla de color con relieve)
// ---------------------------------------------------------------------------

class GameButton extends StatelessWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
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
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [lighten(color), color],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(color: darken(color, 0.3), offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  shadows: outlineShadows(darken(color, 0.45), 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Temblor cuando algo sale mal
// ---------------------------------------------------------------------------

/// Hace temblar a su hijo cada vez que [trigger] AUMENTA.
class ShakeOnChange extends StatefulWidget {
  const ShakeOnChange({super.key, required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  State<ShakeOnChange> createState() => _ShakeOnChangeState();
}

class _ShakeOnChangeState extends State<ShakeOnChange>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  @override
  void didUpdateWidget(covariant ShakeOnChange old) {
    super.didUpdateWidget(old);
    if (widget.trigger > old.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = _c.value;
        final dx = math.sin(t * math.pi * 6) * 10 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Botón de respuesta (juegos de preguntas)
// ---------------------------------------------------------------------------

class AnswerButton extends StatelessWidget {
  const AnswerButton({
    super.key,
    required this.label,
    required this.color,
    required this.state,
    required this.onTap,
    this.fontSize = 24,
    this.icon,
  });

  final String label;
  final Color color;
  final AnswerState state;
  final VoidCallback onTap;
  final double fontSize;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final base = switch (state) {
      AnswerState.correct => const Color(0xFF2EAD5B),
      AnswerState.wrong => const Color(0xFFE5484D),
      _ => color,
    };
    final shownIcon = switch (state) {
      AnswerState.correct => Icons.check_circle_rounded,
      AnswerState.wrong => Icons.cancel_rounded,
      _ => icon,
    };

    final button = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [lighten(base), base],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 3.5),
        boxShadow: [
          BoxShadow(color: darken(base, 0.3), offset: const Offset(0, 5)),
          const BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (shownIcon != null) ...[
              Icon(shownIcon, color: Colors.white, size: fontSize * 1.2),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                shadows: outlineShadows(darken(base, 0.45), 1.3),
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: state == AnswerState.idle,
      label: label,
      excludeSemantics: true,
      child: ShakeOnChange(
        trigger: state == AnswerState.wrong ? 1 : 0,
        child: AnimatedScale(
          scale: state == AnswerState.correct ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          child: AnimatedOpacity(
            opacity: state == AnswerState.dimmed ? 0.5 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: state == AnswerState.idle
                ? Presionable(onTap: onTap, child: button)
                : button,
          ),
        ),
      ),
    );
  }
}

/// Mensaje corto de "¡Correcto!" o "Era...", que aparece con un rebote.
class FeedbackPill extends StatelessWidget {
  const FeedbackPill({super.key, required this.text, required this.good});

  final String text;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final color = good ? const Color(0xFF2EAD5B) : const Color(0xFFE5484D);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: good ? const Color(0xFFE3F9E5) : const Color(0xFFFFE5E5),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color, width: 2.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              good ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: color,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: darken(color, 0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pantalla de resultados: trofeo, estrellas y confeti
// ---------------------------------------------------------------------------

class ResultOverlay extends StatefulWidget {
  const ResultOverlay({
    super.key,
    required this.result,
    required this.texts,
    required this.onPlayAgain,
    required this.onExit,
  });

  final GameResult result;
  final GameTexts texts;
  final VoidCallback onPlayAgain;
  final VoidCallback onExit;

  @override
  State<ResultOverlay> createState() => _ResultOverlayState();
}

class _ResultOverlayState extends State<ResultOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _confetti;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();
    _confetti = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _enter.dispose();
    _confetti.dispose();
    super.dispose();
  }

  /// Progreso (0 a 1) de un tramo de la animación, con su curva.
  double _iv(double a, double b, [Curve curve = Curves.linear]) =>
      Interval(a, b, curve: curve).transform(_enter.value);

  @override
  Widget build(BuildContext context) {
    final r = widget.result;

    return AnimatedBuilder(
      animation: _enter,
      builder: (context, _) {
        final scrim = _iv(0, 0.1);

        return Stack(
          children: [
            Positioned.fill(
              child: Container(
                color: Colors.black.withAlpha((170 * scrim).round()),
              ),
            ),
            if (r.stars >= 4)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _confetti,
                    builder: (context, _) => CustomPaint(
                      painter: _ConfettiPainter(_confetti.value),
                    ),
                  ),
                ),
              ),
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _card(r),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _card(GameResult r) {
    final buttons = _iv(0.85, 1.0).clamp(0.0, 1.0);

    return Container(
      width: 420,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: Colors.white, width: 5),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 20, offset: Offset(0, 12)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.scale(
            scale: _iv(0.0, 0.3, Curves.elasticOut),
            child: Text(r.emoji, style: const TextStyle(fontSize: 80)),
          ),
          Transform.scale(
            scale: _iv(0.2, 0.4, Curves.easeOutBack),
            child: Text(
              r.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w900,
                color: const Color(0xFFFF8A00),
                shadows: outlineShadows(const Color(0xFF7A3B00), 1.5),
              ),
            ),
          ),
          Opacity(
            opacity: _iv(0.35, 0.5).clamp(0.0, 1.0),
            child: Text(
              r.scoreText,
              style: const TextStyle(
                fontSize: 50,
                fontWeight: FontWeight.w900,
                color: Color(0xFF3A2D6B),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 5; i++)
                Transform.scale(
                  scale: _iv(0.45 + i * 0.06, 0.63 + i * 0.06, Curves.easeOutBack),
                  child: Icon(
                    i < r.stars
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 44,
                    color: i < r.stars ? _gold : Colors.grey.shade400,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Opacity(
            opacity: _iv(0.75, 0.95).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 14 * (1 - _iv(0.75, 0.95))),
              child: Text(
                r.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF5B4B8A),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Opacity(
            opacity: buttons,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                GameButton(
                  label: widget.texts.playAgainLabel,
                  icon: Icons.refresh_rounded,
                  color: const Color(0xFF3CC66B),
                  onTap: widget.onPlayAgain,
                ),
                GameButton(
                  label: widget.texts.exitLabel,
                  icon: Icons.sports_esports_rounded,
                  color: const Color(0xFF4DA6FF),
                  onTap: widget.onExit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(this.t);

  final double t;

  static const _colors = [
    Color(0xFFFF6B8B),
    Color(0xFFFFC928),
    Color(0xFF4DD0A1),
    Color(0xFF5BB8FF),
    Color(0xFFB07CFF),
    Color(0xFFFF9A3D),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 44; i++) {
      final x = ((i * 37) % 100) / 100 * size.width;
      final speed = 0.6 + (i % 5) * 0.15;
      final phase = (i * 0.173) % 1.0;
      final y = ((t * speed + phase) % 1.0) * (size.height + 40) - 20;
      final s = 6.0 + (i % 3) * 3;

      canvas.save();
      canvas.translate(x + math.sin(t * 6 + i) * 14, y);
      canvas.rotate(t * 8 + i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: s, height: s * 0.6),
          const Radius.circular(2),
        ),
        Paint()..color = _colors[i % _colors.length],
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}