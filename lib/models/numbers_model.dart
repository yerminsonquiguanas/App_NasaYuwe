import 'package:flutter/material.dart';

import 'text_common_model.dart';

/// Un número con su nombre en Kwe'sx Yuwe, su significado y su sonido.
class NumberItem {
  const NumberItem({
    required this.value,
    required this.word,
    required this.meaning,
    required this.audio,
    required this.color,
  });

  final int value;

  /// Nombre en Kwe'sx Yuwe (p. ej. "Teeçx").
  final String word;

  /// Significado en español (p. ej. "Uno").
  final String meaning;

  final String audio;

  /// Color del botón (y de la rodaja central cuando está seleccionado).
  final Color color;

  /// Cómo se escribe el número ("1", "20", "1000").
  String get text => value.toString();
}

/// Un grupo de números: 1–20, decenas o centenas.
class NumberSection {
  const NumberSection({
    required this.id,
    required this.tabLabel,
    required this.items,
  });

  final String id;
  final String tabLabel;
  final List<NumberItem> items;
}

/// Modelo de la pantalla de números: textos y datos, sin lógica.
class NumbersModel {
  const NumbersModel({
    required this.title,
    required this.common,
    required this.listenLabel,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.sections,
  });

  final String title;
  final TextCommon common;
  final String listenLabel;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final List<NumberSection> sections;

  static final predeterminado = _build();

  static NumbersModel _build() {
    const audioRoot = 'assets/audio/numbers';

    // Un color por número, tomados de su diseño. Las decenas y las centenas
    // usan los diez primeros.
    const palette = [
      Color(0xFF2E9E4F), // 1  verde
      Color(0xFF5DADE2), // 2  celeste
      Color(0xFFF4C20D), // 3  amarillo
      Color(0xFFF08A24), // 4  naranja
      Color(0xFF8E3FA8), // 5  morado
      Color(0xFF1EB5A0), // 6  turquesa
      Color(0xFFE53946), // 7  rojo
      Color(0xFF2F6FDD), // 8  azul
      Color(0xFFE0A526), // 9  dorado
      Color(0xFFF4766B), // 10 salmón
      Color(0xFF8FB596), // 11 verde salvia
      Color(0xFFA98BDB), // 12 lavanda
      Color(0xFFD63C4F), // 13 carmesí
      Color(0xFF22BCD9), // 14 cian
      Color(0xFF8A8F2A), // 15 oliva
      Color(0xFF8E3A8E), // 16 violeta
      Color(0xFFEF7D1A), // 17 naranja oscuro
      Color(0xFF3C3C9E), // 18 índigo
      Color(0xFF9BCB2B), // 19 lima
      Color(0xFFE69A1A), // 20 ámbar
    ];

    // El audio de cada número sigue este patrón:
    //   assets/audio/numbers/<folder>/<prefix><número>.mp3
    NumberSection section({
      required String id,
      required String tab,
      required String folder,
      required String prefix,
      required List<int> values,
      required List<String> words,
      required List<String> meanings,
    }) {
      assert(values.length == words.length && values.length == meanings.length);
      return NumberSection(
        id: id,
        tabLabel: tab,
        items: [
          for (var i = 0; i < values.length; i++)
            NumberItem(
              value: values[i],
              word: words[i],
              meaning: meanings[i],
              audio: '$audioRoot/$folder/$prefix${values[i]}.mp3',
              color: palette[i % palette.length],
            ),
        ],
      );
    }

    return NumbersModel(
      title: 'Números',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar la aplicación',
      sections: [
        section(
          id: 'uno_veinte',
          tab: '1 — 20',
          folder: 'numeros_uno_veinte',
          prefix: 'num_',
          values: [for (var i = 1; i <= 20; i++) i],
          words: const [
            'Teeçx', "Je'z", 'Tek', 'Pahz', 'Tahç',
            'Setx', "Sa't", 'Tawn', 'Kheb', 'Kseba',
            'Kseba teeçx', "Kseba je'z", 'Kseba tek', 'Kseba pahz', 'Kseba tahç',
            'Kseba setx', "Kseba sa't", 'Kseba tawn', 'Kseba kheb', 'Jeba',
          ],
          meanings: const [
            'Uno', 'Dos', 'Tres', 'Cuatro', 'Cinco',
            'Seis', 'Siete', 'Ocho', 'Nueve', 'Diez',
            'Once', 'Doce', 'Trece', 'Catorce', 'Quince',
            'Dieciséis', 'Diecisiete', 'Dieciocho', 'Diecinueve', 'Veinte',
          ],
        ),
        section(
          id: 'decenas',
          tab: 'Decenas',
          folder: 'decenas',
          prefix: 'dec_',
          values: [for (var i = 1; i <= 10; i++) i * 10],
          words: const [
            'Kseba', "Je'ba", 'Teba', 'Paba', 'Taba',
            'Seba', "Sa'ba", 'Tawba', 'Kheba', 'Eçxkahn',
          ],
          meanings: const [
            'Diez', 'Veinte', 'Treinta', 'Cuarenta', 'Cincuenta',
            'Sesenta', 'Setenta', 'Ochenta', 'Noventa', 'Cien',
          ],
        ),
        section(
          id: 'centenas',
          tab: 'Centenas',
          folder: 'centenas',
          prefix: 'cen_',
          values: [for (var i = 1; i <= 10; i++) i * 100],
          words: const [
            'Eçxkahn', "Je'kahn", 'Tekahn', 'Pakahn', 'Takahn',
            'Sekahn', "Sa'kahn", 'Tawkahn', 'Khekahn', 'Pkhab',
          ],
          meanings: const [
            'Cien', 'Doscientos', 'Trescientos', 'Cuatrocientos', 'Quinientos',
            'Seiscientos', 'Setecientos', 'Ochocientos', 'Novecientos', 'Mil',
          ],
        ),
      ],
    );
  }
}