import 'package:flutter/material.dart';

import 'text_common_model.dart';

/// Una consonante del alfabeto con su sonido.
class AlphabetLetter {
  const AlphabetLetter({
    required this.id,
    required this.label,
    required this.audio,
    required this.color,
    this.sticker,
  });

  /// Identificador sin caracteres especiales (ç → c). Se usa para los archivos.
  final String id;

  /// Como se escribe la letra (con ç).
  final String label;

  final String audio;

  /// Color del anillo del botón.
  final Color color;

  /// Adorno opcional junto al botón (p. ej. una pluma para la "p").
  final String? sticker;
}

/// Un grupo de consonantes con su título.
class AlphabetSection {
  const AlphabetSection({required this.title, required this.letters});

  final String title;
  final List<AlphabetLetter> letters;
}

/// Modelo de la pantalla del alfabeto: textos y letras, sin lógica.
class AlphabetModel {
  const AlphabetModel({
    required this.title,
    required this.common,
    required this.sections,
  });

  final String title;
  final TextCommon common;
  final List<AlphabetSection> sections;

  int get total => sections.fold(0, (sum, s) => sum + s.letters.length);

  static final predeterminado = _build();

  static AlphabetModel _build() {
    const audioRoot = 'assets/audio/alphabets';
    const stickerDir = 'assets/images/alphabets';

    // Adornos opcionales: id de la letra → archivo en assets/images/alphabets/.
    const stickers = <String, String>{};

    // Siete colores repartidos con paso 3: dos botones vecinos nunca
    // comparten color, con 3 a 6 columnas.
    const palette = [
      Color(0xFF3DAE5B), // verde
      Color(0xFF2F7FD8), // azul
      Color(0xFF8E4FC9), // morado
      Color(0xFFF2B705), // amarillo
      Color(0xFFE5484D), // rojo
      Color(0xFFF08A24), // naranja
      Color(0xFF1EA7A0), // turquesa
    ];
    var n = 0;

    // El audio de cada letra sigue este patrón:
    //   assets/audio/alphabets/<folder>/<prefix><id>.mp3
    // El id es la letra con la ç convertida en c (çh → ch).
    AlphabetLetter letter(String label, String folder, String prefix) {
      final id = label.replaceAll('ç', 'c');
      final sticker = stickers[id];
      return AlphabetLetter(
        id: id,
        label: label,
        audio: '$audioRoot/$folder/$prefix$id.mp3',
        color: palette[(n++ * 3) % palette.length],
        sticker: sticker == null ? null : '$stickerDir/$sticker',
      );
    }

    AlphabetSection section(
      String title,
      String letters, {
      required String folder,
      required String prefix,
    }) =>
        AlphabetSection(
          title: title,
          letters: [
            for (final l in letters.split(' ')) letter(l, folder, prefix),
          ],
        );

    return AlphabetModel(
      title: 'El alfabeto',
      common: TextCommon.predeterminado,
      sections: [
        section(
          'Consonantes Básicas',
          'p t ç k m n b d z g l s j y w r',
          folder: 'consonante_basica',
          prefix: 'conBasica_',
        ),
        section(
          'Consonantes Palatalizadas',
          'px tx çx kx nx bx dx zx gx lx sx jx vx fx',
          folder: 'consonante_palatalizada',
          prefix: 'conPalatalizada_',
        ),
        section(
          'Consonantes Oclusivas Sordas Aspiradas',
          'ph th çh kh',
          folder: 'con_os_aspirada',
          prefix: 'conOSAspirada_',
        ),
        section(
          'Consonantes Oclusivas Sordas Palatales Aspiradas',
          'pxh txh çxh kxh',
          folder: 'con_osp_aspirada',
          prefix: 'conOSPAspirada_',
        ),
        section(
          'Consonante Retrofleja',
          'rr',
          folder: 'consonante_retrofleja',
          prefix: 'conRetrofleja_',
        ),
      ],
    );
  }
}