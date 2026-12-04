import 'game_model_common.dart';

/// Una pareja: palabra en Kwe'sx Yuwe y su significado en español.
class MatchPair {
  const MatchPair(this.nasa, this.spanish);

  final String nasa;
  final String spanish;
}

/// Modelo del juego "Relaciona palabras": datos y textos, sin lógica.
class MatchGameModel {
  MatchGameModel({
    required this.title,
    required this.roundSize,
    required this.nasaTitle,
    required this.spanishTitle,
    required this.texts,
    required this.pairs,
  });

  final String title;

  /// Cuántas parejas se juegan en cada partida.
  final int roundSize;
  final String nasaTitle;
  final String spanishTitle;
  final GameTexts texts;
  final List<MatchPair> pairs;

  static final predeterminado = MatchGameModel(
    title: 'Relaciona las palabras',
    roundSize: 10,
    nasaTitle: "Kwe'sx Yuwe",
    spanishTitle: 'Español',
    texts: GameTexts.predeterminado,
    pairs: const [
      MatchPair('Yuwe', 'Lengua'),
      MatchPair('Yat', 'Casa'),
      MatchPair('Sek', 'Sol'),
      MatchPair("Yu'", 'Agua'),
      MatchPair('Tata', 'Padre'),
      MatchPair('Uma', 'Madre'),
      MatchPair("Kwe'sx", 'Nosotros'),
      MatchPair('Ipx', 'Fuego'),
      MatchPair('Misx', 'Gato'),
      MatchPair('Tata luul', 'Abuelo'),
      MatchPair('Malula', 'Abuela'),
      MatchPair('Kiwe', 'Tierra'),
      MatchPair('Nus', 'Lluvia'),
      MatchPair("A'", 'Estrella'),
      MatchPair("A'te", 'Luna'),
    ],
  );
}