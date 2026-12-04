import 'text_common_model.dart';

/// Una planta medicinal con su nombre en Nasa Yuwe, su significado, imagen y sonido.
class Plant {
  const Plant({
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

/// Modelo de la pantalla de plantas medicinales.
class PlantsModel {
  const PlantsModel({
    required this.title,
    required this.common,
    required this.listenLabel,
    required this.previousLabel,
    required this.nextLabel,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.plants,
  });

  final String title;
  final TextCommon common;
  final String listenLabel;
  final String previousLabel;
  final String nextLabel;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final List<Plant> plants;

  int get total => plants.length;

  static final predeterminado = _build();

  static PlantsModel _build() {
    const imageDir = 'assets/images/plants';
    const audioDir = 'assets/audio/plants';

    // Función auxiliar para crear plantas
    Plant plant(String id, String word, String meaning, String emoji) => Plant(
          id: id,
          word: word,
          meaning: meaning,
          emoji: emoji,
          image: '$imageDir/planta_$id.png',
          audio: '$audioDir/planta_$id.mp3',
        );

    return PlantsModel(
      title: 'Plantas Medicinales', // O puedes poner 'Las Plantas'
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar la aplicación',
      plants: [
        plant('botoncillo', "Bu'çx", 'Botoncillo', '🌼'),
        plant('barbasco', "Çba'w", 'Barbasco', '🌿'),
        plant('yerbamora', 'Eçx ãwã ziç', 'Yerba mora', '🍃'),
        plant('ruda', 'Luuta', 'Ruda', '🌱'),
        plant('tomillo', 'Neklu', 'Tomillo', '🌾'),
        plant('ortiga', 'Khãas', 'Ortiga', '🍂'),
        plant('yerbachivo', 'Pisxaa jxuth', 'Yerba chivo', '🌿'),
        plant('aloevera', "Bahç na'na", 'Aloe vera', '🪴'),
        plant('coca', 'Ẽsx', 'Coca', '🍃'),
        plant('tabaco', 'Wẽhnx', 'Tabaco', '🍂'),
        plant('paico', 'Paiku', 'Paico', '🌿'),
        plant('alegria', 'Çxayu’ç', 'Alegría', '🌸'),
      ],
    );
  }
}