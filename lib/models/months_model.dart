import 'package:flutter/material.dart';

import 'text_common_model.dart';

/// Un mes con su nombre en Kwe'sx Yuwe, su significado y su sonido.
class Month {
  const Month({
    required this.number,
    required this.id,
    required this.word,
    required this.meaning,
    required this.audio,
    required this.color,
  });

  /// Posición en el año (1 a 12).
  final int number;

  /// Identificador sin tildes (se usa en el nombre del audio).
  final String id;

  /// Nombre en Kwe'sx Yuwe (p. ej. "Menzuw a'te").
  final String word;

  /// Nombre en español (p. ej. "Enero").
  final String meaning;

  final String audio;

  /// Color de la hoja de calendario.
  final Color color;
}

/// Un semestre: título, color de su cinta y sus seis meses.
class MonthsSemester {
  const MonthsSemester({
    required this.title,
    required this.color,
    required this.months,
  });

  final String title;
  final Color color;
  final List<Month> months;
}

/// Modelo de la pantalla de meses: textos y datos, sin lógica.
class MonthsModel {
  const MonthsModel({
    required this.title,
    required this.hint,
    required this.common,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.semesters,
  });

  final String title;
  final String hint;
  final TextCommon common;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final List<MonthsSemester> semesters;

  /// Los 12 meses en orden.
  List<Month> get months => [for (final s in semesters) ...s.months];

  static final predeterminado = _build();

  static MonthsModel _build() {
    const audioDir = 'assets/audio/months';

    // Un color por mes.
    const palette = [
      Color(0xFFE5484D), // 1  enero
      Color(0xFFEC5B8C), // 2  febrero
      Color(0xFF8E5BD9), // 3  marzo
      Color(0xFF2F8FE0), // 4  abril
      Color(0xFF22B3A5), // 5  mayo
      Color(0xFF5DBB3F), // 6  junio
      Color(0xFFF5A300), // 7  julio
      Color(0xFF00A9D6), // 8  agosto
      Color(0xFFE07B1A), // 9  septiembre
      Color(0xFFA0522D), // 10 octubre
      Color(0xFF3F51B5), // 11 noviembre
      Color(0xFF2E7D5B), // 12 diciembre
    ];

    // El audio sigue el patrón del prototipo: mes_enero, mes_febrero...
    Month month(int number, String id, String word, String meaning) => Month(
          number: number,
          id: id,
          word: word,
          meaning: meaning,
          audio: '$audioDir/mes_$id.mp3',
          color: palette[number - 1],
        );

    return MonthsModel(
      title: 'Los Meses',
      hint: 'Toca un mes para escucharlo',
      common: TextCommon.predeterminado,
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar la aplicación',
      semesters: [
        MonthsSemester(
          title: 'Primer semestre',
          color: const Color(0xFFF08A24),
          months: [
            month(1, 'enero', "Menzuw a'te", 'Enero'),
            month(2, 'febrero', "Vis a'te", 'Febrero'),
            month(3, 'marzo', "Txi's a'te", 'Marzo'),
            month(4, 'abril', "Nus a'te", 'Abril'),
            month(5, 'mayo', "Nxun a'te", 'Mayo'),
            month(6, 'junio', "Waç a'te", 'Junio'),
          ],
        ),
        MonthsSemester(
          title: 'Segundo semestre',
          color: const Color(0xFF3F51B5),
          months: [
            // OJO: ¿debería ser "Sek a'te"? (ver nota de revisión)
            month(7, 'julio', 'Sek ate', 'Julio'),
            month(8, 'agosto', "Wejxa a'te", 'Agosto'),
            month(9, 'septiembre', "Kutxh uuj a'te", 'Septiembre'),
            month(10, 'octubre', "Ta'da a'te", 'Octubre'),
            month(11, 'noviembre', "Çxhapuç a'te", 'Noviembre'),
            month(12, 'diciembre', "Khũçx a'te", 'Diciembre'),
          ],
        ),
      ],
    );
  }
}