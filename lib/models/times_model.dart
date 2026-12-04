import 'package:flutter/material.dart';

import 'text_common_model.dart';

/// Un tiempo (mañana, ayer, semana pasada...) con su palabra, emoji y sonido.
class TimeItem {
  const TimeItem({
    required this.id,
    required this.word,
    required this.meaning,
    required this.emoji,
    required this.audio,
    required this.color,
    required this.colorEnd,
    this.isNow = false,
    this.sparkle = false,
  });

  /// Identificador sin tildes (también es parte del nombre del audio).
  final String id;

  /// Palabra en Kwe'sx Yuwe.
  final String word;

  /// Significado en español.
  final String meaning;

  final String emoji;
  final String audio;

  /// Colores del degradado de la ficha (arriba-izquierda y abajo-derecha).
  final Color color;
  final Color colorEnd;

  /// El "presente" de su grupo (Hoy, Semana, Año): borde dorado.
  final bool isNow;

  /// Dibuja estrellitas en el fondo de la ficha.
  final bool sparkle;
}

/// Un grupo de tiempos con su título, ícono y color de pestaña.
class TimeGroup {
  const TimeGroup({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final List<TimeItem> items;
}

/// Modelo de la pantalla de tiempos: textos y datos, sin lógica.
class TimesModel {
  const TimesModel({
    required this.title,
    required this.common,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.groups,
  });

  final String title;
  final TextCommon common;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;

  /// Los grupos en el orden del prototipo (una pestaña por grupo).
  final List<TimeGroup> groups;

  /// Todos los tiempos, en orden.
  List<TimeItem> get items => [for (final g in groups) ...g.items];

  static final predeterminado = _build();

  static TimesModel _build() {
    const audioDir = 'assets/audio/times';

    // Cada par es [arriba-izquierda, abajo-derecha] del degradado.
    // Pasado = violetas y azules, presente = verde, futuro = naranjas y rosa.
    const past2 = [Color(0xFF9B5CFF), Color(0xFF5A22D9)];
    const past1 = [Color(0xFF4DA6FF), Color(0xFF1F5FE0)];
    const present = [Color(0xFF4CE06A), Color(0xFF0FA64A)];
    const future1 = [Color(0xFFFFB82E), Color(0xFFFF6A00)];
    const future2 = [Color(0xFFFF6FA5), Color(0xFFE0185F)];

    // El audio sigue el patrón del prototipo: tiempo_manana, tiempo_ayer...
    TimeItem item(
      String id,
      String word,
      String meaning,
      String emoji,
      List<Color> colors, {
      bool isNow = false,
      bool sparkle = false,
    }) =>
        TimeItem(
          id: id,
          word: word,
          meaning: meaning,
          emoji: emoji,
          audio: '$audioDir/tiempo_$id.mp3',
          color: colors[0],
          colorEnd: colors[1],
          isNow: isNow,
          sparkle: sparkle,
        );

    return TimesModel(
      title: 'Los Tiempos',
      common: TextCommon.predeterminado,
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar la aplicación',
      groups: [
        TimeGroup(
          id: 'partes',
          title: 'Partes del día',
          icon: Icons.wb_twilight_rounded,
          color: const Color(0xFFFF8A00),
          items: [
            item('manana', 'Kuusii', 'Mañana', '🌅',
                const [Color(0xFFFFD93B), Color(0xFFFF7A45)]),
            item('tarde', "Fxi'ze", 'Tarde', '☀️',
                const [Color(0xFF3EC1FF), Color(0xFF1976F2)]),
            item('noche', 'Kus', 'Noche', '🌙',
                const [Color(0xFF7A5BFF), Color(0xFF2A1B7A)],
                sparkle: true),
          ],
        ),
        TimeGroup(
          id: 'dias',
          title: 'Días',
          icon: Icons.today_rounded,
          color: const Color(0xFF2F80FF),
          // En orden cronológico, de izquierda a derecha.
          items: [
            item('anteayer', "Jũ'nakhe", 'Anteayer', '⏪', past2),
            item('ayer', "Jũ'na", 'Ayer', '⬅️', past1),
            item('hoy', 'Ãçxh', 'Hoy', '📍', present,
                isNow: true, sparkle: true),
            item('manana_dia', 'Kuskay', 'Mañana', '➡️', future1),
            item('pasado_manana', 'Kuskuskhe', 'Pasado mañana', '⏩', future2),
          ],
        ),
        TimeGroup(
          id: 'semanas',
          title: 'Semanas',
          icon: Icons.date_range_rounded,
          color: const Color(0xFF8E44FF),
          items: [
            item('semana_pasada', "Jũ'na ki'su", 'Semana pasada', '⬅️', past1),
            item('semana', "Ki'su", 'Semana', '📅', present,
                isNow: true, sparkle: true),
            item('semana_proxima', "Vxite ki'sute", 'Semana próxima', '➡️',
                future1),
          ],
        ),
        TimeGroup(
          id: 'anos',
          title: 'Años',
          icon: Icons.calendar_month_rounded,
          color: const Color(0xFF00BFA5),
          items: [
            // Así aparece también en el diccionario (sin apóstrofo en "Jũna").
            item('ano_pasado', "Jũna a'kafx", 'Año pasado', '⬅️', past1),
            item('ano', "A'kafx", 'Año', '📆', present,
                isNow: true, sparkle: true),
            item('ano_proximo', "Vxite a'kafx", 'Año próximo', '➡️', future1),
          ],
        ),
        TimeGroup(
          id: 'general',
          title: 'Tiempo general',
          icon: Icons.hourglass_bottom_rounded,
          color: const Color(0xFFE91E8C),
          items: [
            item('futuro', 'Wejx yaç', 'Futuro', '🔮',
                const [Color(0xFF22E6C5), Color(0xFF0A9FB5)],
                sparkle: true),
          ],
        ),
      ],
    );
  }
}