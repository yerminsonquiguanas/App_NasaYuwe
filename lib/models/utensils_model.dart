import 'text_common_model.dart';

/// Un utensilio con su nombre en Nasa Yuwe, su significado, imagen y sonido.
class Utensil {
  const Utensil({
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

/// Modelo de la pantalla de utensilios de cocina.
class UtensilsModel {
  const UtensilsModel({
    required this.title,
    required this.common,
    required this.listenLabel,
    required this.previousLabel,
    required this.nextLabel,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.utensils,
  });

  final String title;
  final TextCommon common;
  final String listenLabel;
  final String previousLabel;
  final String nextLabel;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final List<Utensil> utensils;

  int get total => utensils.length;

  static final predeterminado = _build();

  static UtensilsModel _build() {
    const imageDir = 'assets/images/utensils';
    const audioDir = 'assets/audio/utensils';

    Utensil utensil(String id, String word, String meaning, String emoji) => Utensil(
          id: id,
          word: word,
          meaning: meaning,
          emoji: emoji,
          image: '$imageDir/utensil_$id.png',
          audio: '$audioDir/utencilio_$id.mp3',
        );

    return UtensilsModel(
      title: 'Utensilios de Cocina',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar la aplicación',
      utensils: [
        utensil('olla', 'Mitxh', 'Olla', '🍲'),
        utensil('cuchillo', 'Kçxilx', 'Cuchillo', '🔪'),
        utensil('cuchara', "Çxa'tx", 'Cuchara', '🥄'),
        utensil('plato', 'Biçx', 'Plato', '🍽️'),
        utensil('molino', "Lu'lnas", 'Molino', '🌾'),
        utensil('cucharon', 'Ejwa', 'Cucharón de madera', '🥣'),
        utensil('sabra', 'Khudwa', 'Sabra', '🪵'),
        utensil('fogon', "Ipx ka't", 'Fogón', '🔥'),
        utensil('callana', "Çxi'la", 'Callana', '🍳'),
        utensil('cernidor', "A'çhanisa", 'Cernidor', '🕸️'),
        utensil('vaso', "Çxa'y", 'Vaso', '🥛'),
        utensil('estufa', 'Çaam mitxh ahwa', 'Estufa', '🍳'),
      ],
    );
  }
}