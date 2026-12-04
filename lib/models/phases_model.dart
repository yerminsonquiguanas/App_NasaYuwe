import 'text_common_model.dart';

/// Una fase lunar con su nombre en Nasa Yuwe, su significado, imagen y sonido.
class MoonPhase {
  const MoonPhase({
    required this.id,
    required this.word,
    required this.meaning,
    required this.emoji,
    required this.image,
    required this.audio,
  });

  final String id;
  final String word;
  final String meaning;
  final String emoji;
  final String image;
  final String audio;
}

/// Modelo de la pantalla de fases lunares.
class MoonPhasesModel {
  const MoonPhasesModel({
    required this.title,
    required this.common,
    required this.listenLabel,
    required this.previousLabel,
    required this.nextLabel,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.phases,
  });

  final String title;
  final TextCommon common;
  final String listenLabel;
  final String previousLabel;
  final String nextLabel;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final List<MoonPhase> phases;

  int get total => phases.length;

  static final predeterminado = _build();

  static MoonPhasesModel _build() {
    const imageDir = 'assets/images/phases';
    const audioDir = 'assets/audio/phases';

    MoonPhase phase(String id, String word, String meaning, String emoji) => MoonPhase(
          id: id,
          word: word,
          meaning: meaning,
          emoji: emoji,
          image: '$imageDir/moon_$id.png',
          audio: '$audioDir/moon_$id.mp3',
        );

    return MoonPhasesModel(
      title: 'Fases Lunares',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar la aplicación',
      phases: [
        phase('bebe', "Nyafx a'te luuçx", 'Luna bebé', '🌑'),
        phase('ninasubiendo', "A'te luuçx putxtesa", 'Luna niña subiendo por el occidente', '🌒'),
        phase('senorita', "A'te kna'sa", 'Luna señorita', '🌓'),
        phase('madre', "A'te thẽ'jesa", 'Luna madre', '🌔'),
        phase('mayor', "A'te thẽ'jsa", 'Luna mayor', '🌕'),
        phase('brava', "A'te ki' luuçxçsa", 'Luna brava', '🌖'),
        phase('bravaregreso', "A'te thakwej putxtesa", 'Luna brava de regreso a la niñez', '🌗'),
        phase('encasa', "A'te ikhna pa'jnxi", 'Luna en casa', '🌘'),
      ],
    );
  }
}