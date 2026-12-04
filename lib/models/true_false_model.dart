import 'game_model_common.dart';

/// Una afirmación: frase en Kwe'sx Yuwe, su traducción y si es cierta.
class TfStatement {
  const TfStatement(this.nasa, this.spanish, this.answer);

  final String nasa;

  /// La traducción que se debe juzgar.
  final String spanish;

  /// true = la traducción es correcta.
  final bool answer;
}

/// Modelo del juego "Verdadero o falso": datos y textos, sin lógica.
class TrueFalseModel {
  TrueFalseModel({
    required this.title,
    required this.rounds,
    required this.trueLabel,
    required this.falseLabel,
    required this.meansLabel,
    required this.texts,
    required this.statements,
  });

  final String title;
  final int rounds;
  final String trueLabel;
  final String falseLabel;
  final String meansLabel;
  final GameTexts texts;
  final List<TfStatement> statements;

  static final predeterminado = TrueFalseModel(
    title: 'Verdadero o Falso',
    rounds: 10,
    trueLabel: 'Verdadero',
    falseLabel: 'Falso',
    meansLabel: 'Significa',
    texts: GameTexts.predeterminado,
    statements: const [
      TfStatement('Kiwe wala', 'Mi mamá me ama', false),
      TfStatement('Naa alku çxihme', 'Este perro es blanco', true),
      TfStatement("Txaa kutxh beha'", 'Ese maíz es rojo', true),
      TfStatement("Misx luuçxkwe khuuça'", 'El gatico es gris', true),
      TfStatement("A'te zxiçxkwe", 'El sol es bonito', false),
      TfStatement('Pahz pisxaa', 'Cuatro ovejas', true),
      TfStatement('Adx uma Teresa yase', 'Mi mamá se llama Teresa', true),
      TfStatement('Txaa klaa leçxkwe', 'La vaca es grande', false),
      TfStatement("Alku's pa'yana usa'", 'Está llamando al perro', true),
      TfStatement('Txaa luuçx uykwe ẽs jipha', 'El ovejo tiene garrapatas', false),
      TfStatement('Ukwe kseba atalx jipth', 'Yo tengo 10 (diez) gallinas', true),
      TfStatement('Ĩkh sena wala', 'El charco tiene peces', false),
      TfStatement(
        "Naa plad ya'ja sena duja",
        'La jigra de plátano pesa demasiado',
        true,
      ),
      TfStatement("Weçxa m'pes", 'Regálame un beso', true),
      TfStatement('Wẽdx sena wẽta', 'Fui a pescar', false),
      TfStatement("Ki' puutxuyunja'w", 'Hasta luego', true),
      TfStatement('Tahç çxaju', 'Diez piñas', false),
      TfStatement('Atalx beh setx ziç jipha', 'La gallina tiene cinco huevos', true),
      TfStatement('Kaça çuth ūwẽk', 'El armadillo come frijol', false),
      TfStatement("Kuskay we'pen ujuesthaw", 'Mañana vamos al páramo', true),
    ],
  );
}