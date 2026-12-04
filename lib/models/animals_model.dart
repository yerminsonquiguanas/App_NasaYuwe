import 'text_common_model.dart';

/// Un animal con su nombre en Kwe'sx Yuwe, su significado, imagen y sonido.
class Animal {
  const Animal({
    required this.id,
    required this.word,
    required this.meaning,
    required this.emoji,
    required this.image,
    required this.audio,
  });

  /// Identificador sin tildes ni caracteres especiales (se usa en los archivos).
  final String id;

  /// Nombre en Kwe'sx Yuwe (p. ej. "jiba").
  final String word;

  /// Significado en español (p. ej. "Caballo").
  final String meaning;

  /// Emoji de la ficha izquierda (y ilustración de respaldo).
  final String emoji;

  final String image;
  final String audio;
}

/// Modelo de la pantalla de animales: textos y datos, sin lógica.
class AnimalsModel {
  const AnimalsModel({
    required this.title,
    required this.common,
    required this.listenLabel,
    required this.previousLabel,
    required this.nextLabel,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.animals,
  });

  final String title;
  final TextCommon common;
  final String listenLabel;
  final String previousLabel;
  final String nextLabel;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final List<Animal> animals;

  int get total => animals.length;

  static final predeterminado = _build();

  static AnimalsModel _build() {
    const imageDir = 'assets/images/animals';
    const audioDir = 'assets/audio/animals';

    // Imagen y audio comparten el nombre base: animal_<id>.jpg / animal_<id>.mp3
    Animal animal(String id, String word, String meaning, String emoji) =>
        Animal(
          id: id,
          word: word,
          meaning: meaning,
          emoji: emoji,
          image: '$imageDir/anim_$id.jpg',
          audio: '$audioDir/anim_$id.mp3',
        );

    return AnimalsModel(
      title: 'Los Animales',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar la aplicación',
      animals: [
        animal('caballo', 'jiba', 'Caballo', '🐴'),
        animal('gato', 'misx', 'Gato', '🐱'),
        animal('gallina', 'atalx', 'Gallina', '🐔'),
        animal('cerdo', 'Kuçxi', 'Cerdo', '🐷'),
        animal('pato', "yuwe'sx", 'Pato', '🦆'),
        animal('cuy', 'fxiç', 'Cuy', '🐭'),
        animal('oveja', 'piisxa', 'Oveja', '🐑'),
        animal('paloma', 'tub', 'Paloma', '🕊️'),
        animal('cabra', 'kapla', 'Cabra', '🐐'),
        animal('ardilla', 'sxuma', 'Ardilla', '🐿️'),
        animal('cusumbo', 'Kaça', 'Cusumbo', '🦝'),
        animal('venado', 'çxavxi', 'Venado', '🦌'),
      ],
    );
  }
}