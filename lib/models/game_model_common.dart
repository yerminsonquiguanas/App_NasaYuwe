import 'text_common_model.dart';

/// Estado visual de un botón de respuesta.
enum AnswerState { idle, correct, wrong, dimmed }

/// Estado visual de una ficha del juego de relacionar.
enum TileState { idle, selected, matched, wrong }

/// Resultado final de un juego, listo para mostrarse.
class GameResult {
  const GameResult({
    required this.title,
    required this.scoreText,
    required this.message,
    required this.stars,
    this.perfect = false,
  });

  final String title;
  final String scoreText;
  final String message;

  /// De 0 a 5.
  final int stars;
  final bool perfect;

  String get emoji => perfect
      ? '🏆'
      : stars >= 4
          ? '🌟'
          : stars >= 3
              ? '🎉'
              : '💪';

  /// Para juegos de preguntas: [score] aciertos de [total].
  factory GameResult.fromScore(int score, int total) {
    final p = total == 0 ? 0 : (score * 100 / total).floor();
    final text = '$score / $total';

    if (p == 100) {
      return GameResult(
        title: '¡PERFECTO!',
        scoreText: text,
        message: '¡Eres un verdadero experto!',
        stars: 5,
        perfect: true,
      );
    }
    if (p >= 80) {
      return GameResult(
        title: '¡EXCELENTE!',
        scoreText: text,
        message: '¡Muy buen trabajo!',
        stars: 4,
      );
    }
    if (p >= 60) {
      return GameResult(
        title: '¡MUY BIEN!',
        scoreText: text,
        message: 'Puedes mejorar, ¡sigue así!',
        stars: 3,
      );
    }
    if (p >= 40) {
      return GameResult(
        title: '¡BIEN!',
        scoreText: text,
        message: 'Sigue practicando',
        stars: 2,
      );
    }
    return GameResult(
      title: '¡ÁNIMO!',
      scoreText: text,
      message: 'Con práctica lo lograrás',
      stars: 1,
    );
  }
}

/// Textos que comparten todas las pantallas de juegos.
class GameTexts {
  GameTexts({
    required this.common,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.restartLabel,
    required this.playAgainLabel,
    required this.exitLabel,
  });

  final TextCommon common;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final String restartLabel;
  final String playAgainLabel;
  final String exitLabel;

  static final predeterminado = GameTexts(
    common: TextCommon.predeterminado,
    backLabel: 'Volver',
    homeLabel: 'Ir al inicio',
    closeLabel: 'Cerrar la aplicación',
    restartLabel: 'Reiniciar',
    playAgainLabel: 'Jugar de nuevo',
    exitLabel: 'Volver a los juegos',
  );
}