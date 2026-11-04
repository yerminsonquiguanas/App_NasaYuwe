import 'package:flutter/material.dart';

import 'text_common_model.dart';

/// Botón de una vocal (a, e, i, u...) con su sonido.
class VowelLetter {
  const VowelLetter({
    required this.letter,
    required this.color,
    required this.audio,
  });

  final String letter;
  final Color color;
  final String audio;
}

/// Un ejemplo: palabra en Kwe'sx Yuwe con su significado, imagen y audio.
class VowelExample {
  const VowelExample({
    required this.vowel,
    required this.word,
    required this.meaning,
    required this.image,
    required this.audio,
  });

  /// Vocal a la que pertenece el ejemplo.
  final String vowel;
  final String word;
  final String meaning;
  final String image;
  final String audio;
}

/// Modelo de una lección de vocales (una de las 8 categorías).
class VowelLessonModel {
  const VowelLessonModel({
    required this.id,
    required this.title,
    required this.common,
    required this.listenLabel,
    required this.previousLabel,
    required this.nextLabel,
    required this.vowels,
    required this.examples,
  });

  final String id;
  final String title;
  final TextCommon common;
  final String listenLabel;
  final String previousLabel;
  final String nextLabel;
  final List<VowelLetter> vowels;
  final List<VowelExample> examples;

  VowelLetter vowelOf(String letter) =>
      vowels.firstWhere((v) => v.letter == letter);

  /// Posición del primer ejemplo de esa vocal (-1 si no hay).
  int firstIndexOf(String letter) =>
      examples.indexWhere((e) => e.vowel == letter);

  /// Lección de la categoría con ese id, o null si aún no está construida.
  static VowelLessonModel? forCategory(String? id) => switch (id) {
        'sencillas' => simple,
        'largas' => long,
        'nasales_alargadas' => longLarged,
        'nasales' => simpleNasales,
        'nasales_interruptas' => simpleNaInterruptas,
        'interruptas' => simpleInterruptas,
        'nasales_aspiradas' => longAspiradas,
        'aspiradas' => simpleAspiradas,
        _ => null,
      };

  static const _colorA = Color(0xFFFF7EB6);
  static const _colorE = Color(0xFFC2185B);
  static const _colorI = Color(0xFFFFB300);
  static const _colorU = Color(0xFF1FB5E5);

  // Vocales sencillas: a, e, i, u
  static final simple = _buildSimple();

  static VowelLessonModel _buildSimple() {
    // Carpetas reales del proyecto.
    const images = 'assets/images/vocals/vocales_sencillas';
    const audio = 'assets/audio/vocals/vocals_sencillas';

    // Cada ejemplo usa el MISMO nombre base para imagen (.jpg) y audio (.mp3).
    VowelExample ex(String vowel, String word, String meaning, String file) =>
        VowelExample(
          vowel: vowel,
          word: word,
          meaning: meaning,
          image: '$images/$file.jpg',
          audio: '$audio/$file.mp3',
        );

    // Sonido de la vocal sola: vocalSencilla_a.mp3, vocalSencilla_e.mp3...
    VowelLetter vowel(String letter, Color color) => VowelLetter(
          letter: letter,
          color: color,
          audio: '$audio/vocal_$letter.mp3',
        );

    return VowelLessonModel(
      id: 'sencillas',
      title: 'Vocales sencillas',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      vowels: [
        vowel('a', _colorA),
        vowel('e', _colorE),
        vowel('i', _colorI),
        vowel('u', _colorU),
      ],
      examples: [
        ex('a', 'alku', 'perro', 'vocalSencilla_a1'),
        ex('e', 'eç', 'hoja', 'vocalSencilla_e1'),
        ex('i', 'ipx', 'fuego', 'vocalSencilla_i1'),
        ex('u', 'ul', 'serpiente', 'vocalSencilla_u1'),
        ex('a', 'afx', 'guama', 'vocalSencilla_a2'),
        ex('e', 'eh', 'maíz', 'vocalSencilla_e2'),
        ex('i', 'idx', 'tú', 'vocalSencilla_i2'),
        ex('u', 'uhçe', 'aguacate', 'vocalSencilla_u2'),
      ],
    );
  }

  // Vocales largas: aa, ee, ii, uu
  static final long = _buildLong();

  static VowelLessonModel _buildLong() {
    const images = 'assets/images/vocals/vocales_largas';
    const audio = 'assets/audio/vocals/vocals_largas';

    VowelExample ex(String vowel, String word, String meaning, String file) =>
        VowelExample(
          vowel: vowel,
          word: word,
          meaning: meaning,
          image: '$images/$file.jpg',
          audio: '$audio/$file.mp3',
        );

    // Sonido de la vocal sola: vocalLarga_aa.mp3, vocalLarga_ee.mp3...
    VowelLetter vowel(String letter, Color color) => VowelLetter(
          letter: letter,
          color: color,
          audio: '$audio/vocal_$letter.mp3',
        );

    return VowelLessonModel(
      id: 'largas',
      title: 'Vocales largas',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      vowels: [
        vowel('aa', _colorA),
        vowel('ee', _colorE),
        vowel('ii', _colorI),
        vowel('uu', _colorU),
      ],
      examples: [
        ex('aa', "kaakhe'j", 'asar', 'vla_aa1'),
        ex('ee', 'Buta wee', 'sarampión', 'vla_ee1'),
        ex('ii', 'iika', 'golpear', 'vla_ii1'),
        ex('uu', 'çxajuu', 'piña', 'vla_uu1'),
        ex('aa', 'klaa', 'vaca', 'vla_aa2'),
        ex('ee', 'Deezx', 'dormilón', 'vla_ee2'),
        ex('ii', 'Lxiinu', 'español', 'vla_ii2'),
        ex('uu', 'Luuçx', 'niño', 'vla_uu2'),
      ],
    );
 }

  // Vocales nasales alargadas: ãa, ẽe, ĩi, ũu
  static final longLarged = _buildLongLarged();

  static VowelLessonModel _buildLongLarged() {
    const images = 'assets/images/vocals/vocales_nasales_alargadas';
    const audio = 'assets/audio/vocals/vocals_nasales_alargadas';

    VowelExample ex(String vowel, String word, String meaning, String file) =>
        VowelExample(
          vowel: vowel,
          word: word,
          meaning: meaning,
          image: '$images/$file.png',
          audio: '$audio/$file.mp3',
        );

    // Sonido de la vocal nasal alargada sola: vocalNasalesAlargadas_ãa.mp3, vocalNasalesAlargadas_ẽe.mp3...
    VowelLetter vowel(String letter, Color color) => VowelLetter(
          letter: letter,
          color: color,
          audio: '$audio/vocal_$letter.mp3',
        );

    return VowelLessonModel(
      id: 'nasales_alargadas',
      title: 'Vocales nasales alargadas',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      vowels: [
        vowel('ãa', _colorA),
        vowel('ẽe', _colorE),
        vowel('ĩi', _colorI),
        vowel('ũu', _colorU),
      ],
      examples: [
        ex('ãa', "Khãas", 'ortiga', 'vna_aa1'),
        ex('ẽe', 'ẽewẽ', 'estrella fugaz / cometa', 'vna_ee1'),
        ex('ĩi', 'ĩisx', 'anciano / viejo', 'vna_ii1'),
        ex('ũu', 'ũus', 'corazón', 'vna_uu1'),
        ex('ãa', 'tãaph', 'nube', 'vna_aa2'),
        ex('ẽe', 'ẽekathẽ', 'trueno', 'vna_ee2'),
        ex('ĩi', 'ĩiç', 'naríz', 'vna_ii2'),
        ex('ũu', 'Kxthũus', 'arco iris', 'vna_uu2'),
      ],
    );
 }

 // Vocales nasales sencillas: ã, ẽ, ĩ, ũ
  static final simpleNasales = _buildSimpleNasales();

  static VowelLessonModel _buildSimpleNasales() {
    const images = 'assets/images/vocals/vocales_nasales';
    const audio = 'assets/audio/vocals/vocals_nasales';

    VowelExample ex(String vowel, String word, String meaning, String file) =>
        VowelExample(
          vowel: vowel,
          word: word,
          meaning: meaning,
          image: '$images/$file.jpg',
          audio: '$audio/$file.mp3',
        );

    // Sonido de la vocal nasal sola: vocal_ã.mp3, vocal_ẽ.mp3...
    VowelLetter vowel(String letter, Color color) => VowelLetter(
          letter: letter,
          color: color,
          audio: '$audio/vocal_$letter.mp3',
        );

    return VowelLessonModel(
      id: 'nasales',
      title: 'Vocales nasales',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      vowels: [
        vowel('ã', _colorA),
        vowel('ẽ', _colorE),
        vowel('ĩ', _colorI),
        vowel('ũ', _colorU),
      ],
      examples: [
        ex('ã', "Wãwã", 'abejón', 'vnas_a1'),
        ex('ẽ', 'Kaplakwẽ', 'cabrito', 'vnas_e1'),
        ex('ĩ', 'ĩsxiija', 'mentir', 'vnas_i1'),
        ex('ũ', 'Knenxũ', 'guineo', 'vnas_u1'),
        ex('ã', 'Wãka', 'cangrejo', 'vnas_a2'),
        ex('ẽ', 'ẽs', 'piojo', 'vnas_e2'),
        ex('ĩ', "Yu' ĩçh", 'manantial', 'vnas_i2'),
        ex('ũ', "Syũla kna'sa", 'señorita blanca', 'vnas_u2'),
      ],
    );
 }

 // Vocales nasales interruptas: ã', ẽ', ĩ', ũ' (con sonido de corte)
  static final simpleNaInterruptas = _buildSimpleNaInterruptas();

  static VowelLessonModel _buildSimpleNaInterruptas() {
    const images = 'assets/images/vocals/vocales_nasales_interruptas';
    const audio = 'assets/audio/vocals/vocals_nasales_interruptas';

    VowelExample ex(String vowel, String word, String meaning, String file) =>
        VowelExample(
          vowel: vowel,
          word: word,
          meaning: meaning,
          image: '$images/$file.png',
          audio: '$audio/$file.mp3',
        );

    // Sonido de la vocal nasal interrupta sola: vocal_ã'.mp3, vocal_ẽ'.mp3...
    VowelLetter vowel(String letter, Color color, String audioFile) => VowelLetter(
          letter: letter,
          color: color,
          audio: '$audio/$audioFile.mp3',
        );

    return VowelLessonModel(
      id: 'nasales_interruptas',
      title: 'Vocales nasales interruptas',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      vowels: [
        vowel("ã'", _colorA, 'vocal_nai_a'),
        vowel("ẽ'", _colorE, 'vocal_nai_e'),
        vowel("ĩ'", _colorI, 'vocal_nai_i'),
        vowel("ũ'", _colorU, 'vocal_nai_u'),
      ],
      examples: [
        ex("ã'", "ã'", 'estrella', 'vnai_a1'),
        ex("ẽ'", "yakhthẽ'j", 'hermano', 'vnai_e1'),
        ex("ĩ'", "ĩ'çe'jsa", 'cocinera', 'vnai_i1'),
        ex("ũ'", "ũ'wẽ", 'comer', 'vnai_u1'),
        ex("ã'", "ã's", 'arracacha', 'vnai_a2'),
        ex("ẽ'", "thẽ'jwe'sx", 'mayores', 'vnai_e2'),
        ex("ĩ'", "njĩ'j", 'madre', 'vnai_i2'),
        ex("ũ'", "ũ'ne", 'llorar', 'vnai_u2'),
      ],
    );
 }

 // Vocales interruptas: a', e', i', u' (con sonido de corte)
  static final simpleInterruptas = _buildSimpleInterruptas();

  static VowelLessonModel _buildSimpleInterruptas() {
    const images = 'assets/images/vocals/vocales_interruptas';
    const audio = 'assets/audio/vocals/vocals_interruptas';

    VowelExample ex(String vowel, String word, String meaning, String file) =>
        VowelExample(
          vowel: vowel,
          word: word,
          meaning: meaning,
          image: '$images/$file.jpg',
          audio: '$audio/$file.mp3',
        );

    // Sonido de la vocal interrupta sola: vocal_a'.mp3, vocal_e'.mp3...
    VowelLetter vowel(String letter, Color color, String audioFile) => VowelLetter(
          letter: letter,
          color: color,
          audio: '$audio/$audioFile.mp3',
        );

    return VowelLessonModel(
      id: 'interruptas',
      title: 'Vocales interruptas',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      vowels: [
        vowel("a'", _colorA, 'vocal_ia'),
        vowel("e'", _colorE, 'vocal_ie'),
        vowel("i'", _colorI, 'vocal_ii'),
        vowel("u'", _colorU, 'vocal_iu'),
      ],
      examples: [
        ex("a'", "a'te", 'luna', 'vin_ej1'),
        ex("e'", "e'wçxa", 'hola', 'vin_ej2'),
        ex("i'", "kafxi'j", 'cavar / escarbar', 'vin_ej3'),
        ex("u'", "ku'ju", 'bailar', 'vin_ej4'),
        ex("a'", "ka'ka", 'papa', 'vin_ej5'),
        ex("e'", "e'kx", 'leña', 'vin_ej6'),
        ex("i'", "ki'na", 'cascada', 'vin_ej7'),
        ex("u'", "yu'", 'agua', 'vin_ej8'),
      ],
    );
 }

 // Vocales nasales aspiradas: ãh, ẽh, ĩh, ũh (con sonido de aspiración)
  static final longAspiradas = _buildLongAspiradas();

  static VowelLessonModel _buildLongAspiradas() {
    const images = 'assets/images/vocals/vocales_nasales_aspiradas';
    const audio = 'assets/audio/vocals/vocals_nasales_aspiradas';

    VowelExample ex(String vowel, String word, String meaning, String file) =>
        VowelExample(
          vowel: vowel,
          word: word,
          meaning: meaning,
          image: '$images/$file.jpg',
          audio: '$audio/$file.mp3',
        );

    // Sonido de la vocal nasal aspirada: vocal_ãh.mp3, vocal_ẽh.mp3...
    VowelLetter vowel(String letter, Color color, String audioFile) => VowelLetter(
          letter: letter,
          color: color,
          audio: '$audio/$audioFile.mp3',
        );

    return VowelLessonModel(
      id: 'nasales_aspiradas',
      title: 'Vocales nasales aspiradas',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      vowels: [
        vowel("ãh", _colorA, 'vocaln_ah'),
        vowel("ẽh", _colorE, 'vocaln_eh'),
        vowel("ĩh", _colorI, 'vocaln_ih'),
        vowel("ũh", _colorU, 'vocaln_uh'),
      ],
      examples: [
        ex("ãh", "kãhpx", 'conejo', 'vnaa_ej1'),
        ex("ẽh", "khẽhe", 'descender', 'vnaa_ej2'),
        ex("ĩh", "ĩhpa", 'disparar', 'vnaa_ej3'),
        ex("ũh", "nxũhz", 'aguja', 'vnaa_ej4'),
        ex("ãh", "phãhã", 'toser', 'vnaa_ej5'),
        ex("ẽh", "pẽhy", 'pedir', 'vnaa_ej6'),
        ex("ĩh", "nus kĩh", 'llover', 'vnaa_ej7'),
        ex("ũh", "neejxũj", 'traer', 'vnaa_ej8'),
      ],
    );
 }

 // Vocales aspiradas: ah, eh, ih, uh (con sonido de aspiración)
  static final simpleAspiradas = _buildSimpleAspiradas(); 
  
  static VowelLessonModel _buildSimpleAspiradas() {
    const images = 'assets/images/vocals/vocales_aspiradas';
    const audio = 'assets/audio/vocals/vocals_aspiradas';

    VowelExample ex(String vowel, String word, String meaning, String file) =>
        VowelExample(
          vowel: vowel,
          word: word,
          meaning: meaning,
          image: '$images/$file.jpg',
          audio: '$audio/$file.mp3',
        );

    // Sonido de la vocal aspirada sola: vocal_ah.mp3, vocal_eh.mp3...
    VowelLetter vowel(String letter, Color color, String audioFile) => VowelLetter(
          letter: letter,
          color: color,
          audio: '$audio/$audioFile.mp3',
        );

    return VowelLessonModel(
      id: 'aspiradas',
      title: 'Vocales aspiradas',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      previousLabel: 'ANTERIOR',
      nextLabel: 'SIGUIENTE',
      vowels: [
        vowel("ah", _colorA, 'vocal_ah'),
        vowel("eh", _colorE, 'vocal_eh'),
        vowel("ih", _colorI, 'vocal_ih'),
        vowel("uh", _colorU, 'vocal_uh'),
      ],
      examples: [
        ex("ah", "ahçe", 'odiar', 'vas_ej1'),
        ex("eh", "ehd", 'sismo', 'vas_ej2'),
        ex("ih", "sxihka", 'reirse', 'vas_ej3'),
        ex("uh", "uh", 'aguila', 'vas_ej4'),
        ex("ah", "bahç", 'cabuya', 'vas_ej5'),
        ex("eh", "smehme", 'mariposa', 'vas_ej6'),
        ex("ih", "tub çxihme", 'paloma', 'vas_ej7'),
        ex("uh", "uuhsa", 'agricultor', 'vas_ej8'),
      ],
    );
 }
}