import 'game_model_common.dart';

/// Modelo de la sopa de letras: tamaño, palabras y textos, sin lógica.
class WordSearchModel {
  WordSearchModel({
    required this.title,
    required this.size,
    required this.words,
    required this.alphabet,
    required this.wordsTitle,
    required this.hintLabel,
    required this.instruction,
    required this.texts,
  });

  final String title;

  /// Lado de la cuadrícula (12 → 12 × 12).
  final int size;

  /// Palabras a encontrar, como se muestran en la lista.
  final List<String> words;

  /// Letras con las que se rellena el resto del tablero.
  final String alphabet;

  final String wordsTitle;
  final String hintLabel;
  final String instruction;
  final GameTexts texts;

  static final predeterminado = WordSearchModel(
    title: 'Sopa de letras',
    size: 12,
    words: const [
      'EWÇXA',
      'JIBA',
      'KITE',
      'ATALX',
      'UH',
      'LUUÇX',
      'ALKU',
      'PIÇKWE',
      'KIWE',
      'KUBX',
      'MISX',
      'SXUMA',
      'SXITA',
    ],
    alphabet: 'ABCDEFGHIJKLMNOPQRSTUVWXYZÇ',
    wordsTitle: 'Palabras',
    hintLabel: 'Pista',
    instruction: 'Arrastra el dedo sobre las letras para formar una palabra',
    texts: GameTexts.predeterminado,
  );
}