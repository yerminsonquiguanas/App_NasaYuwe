import 'game_model_common.dart';

/// Un animal del juego: su nombre en Kwe'sx Yuwe, imagen y emoji de respaldo.
class GameAnimal {
  const GameAnimal({
    required this.id,
    required this.name,
    required this.emoji,
    required this.image,
  });

  final String id;
  final String name;
  final String emoji;
  final String image;
}

/// Modelo del juego "Los animales": datos y textos, sin lógica.
class AnimalsGameModel {
  AnimalsGameModel({
    required this.title,
    required this.rounds,
    required this.texts,
    required this.animals,
    required this.extraNames,
  });

  final String title;
  final int rounds;
  final GameTexts texts;
  final List<GameAnimal> animals;

  /// Nombres que solo se usan como opciones incorrectas (no tienen imagen).
  final List<String> extraNames;

  /// Todos los nombres posibles para armar las opciones.
  List<String> get namePool => {
        for (final a in animals) a.name,
        ...extraNames,
      }.toList();

  static final predeterminado = _build();

  static AnimalsGameModel _build() {
    // Mismas imágenes del módulo de animales: animal_<id>.jpg
    const imageDir = 'assets/images/games/animals';

    GameAnimal animal(String id, String name, String emoji) => GameAnimal(
          id: id,
          name: name,
          emoji: emoji,
          image: '$imageDir/ani_$id.png',
        );

    return AnimalsGameModel(
      title: 'Los Animales',
      rounds: 10,
      texts: GameTexts.predeterminado,
      extraNames: const ['Kaça'],
      animals: [
        animal('perro', 'Alku', '🐶'),
        animal('gato', 'Misx', '🐱'),
        animal('vaca', 'Klaa', '🐮'),
        animal('caballo', 'Jiba', '🐴'),
        animal('gallina', 'Atalx', '🐔'),
        animal('pato', "Yu'wesx", '🦆'),
        animal('cerdo', 'Kuçxi', '🐷'),
        animal('cabra', 'Kapla', '🐐'),
        animal('conejo', 'Kahpx', '🐰'),
        animal('cuy', 'Fiç', '🐹'),
        animal('paloma', 'Tub', '🕊️'),
        animal('pez', 'Wẽdx', '🐟'),
        animal('ardilla', 'Sxuma', '🐿️'),
        animal('armadillo', 'Sxita', '🐾'),
        animal('venado', 'Çxavx', '🦌'),
        animal('tigre', 'Misx Wala', '🐯'),
        animal('pavo', 'Sxpipi', '🦃'),
        animal('caracol', 'Sxape', '🐌'),
        animal('serpiente', 'Ul', '🐍'),
        animal('aguila', 'Uh', '🦅'),
        animal('gallinazo', "Meh'wesx", '🐦'),
        animal('guatin', 'Nxupx', '🐀'),
        animal('gusano', 'Was', '🐛'),
        animal('condor', 'Khdul', '🦅'),
      ],
    );
  }
}