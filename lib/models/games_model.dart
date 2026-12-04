import 'package:flutter/material.dart';

import '../core/constants/app_routes.dart';
import 'game_model_common.dart';

/// Una tarjeta del menú: un juego.
class GameInfo {
  const GameInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.colorEnd,
    required this.route,
  });

  final String id;
  final String title;
  final String subtitle;
  final String emoji;

  /// Degradado de la tarjeta (arriba-izquierda y abajo-derecha).
  final Color color;
  final Color colorEnd;
  final String route;
}

/// Modelo del menú de juegos: textos y lista de juegos.
class GamesModel {
  GamesModel({
    required this.title,
    required this.playLabel,
    required this.texts,
    required this.games,
  });

  final String title;
  final String playLabel;
  final GameTexts texts;
  final List<GameInfo> games;

  static final predeterminado = GamesModel(
    title: 'Juegos',
    playLabel: '¡JUGAR!',
    texts: GameTexts.predeterminado,
    games: const [
      GameInfo(
        id: 'sopa',
        title: 'Sopa de letras',
        subtitle: 'Encuentra las palabras escondidas',
        emoji: '🔤',
        color: Color(0xFF5BC8FF),
        colorEnd: Color(0xFF2F7FE0),
        route: AppRoutes.juegoSopa,
      ),
      GameInfo(
        id: 'animales',
        title: 'Los animales',
        subtitle: '¿Cómo se llama este animal?',
        emoji: '🦁',
        color: Color(0xFF8DE86B),
        colorEnd: Color(0xFF2EAD5B),
        route: AppRoutes.juegoAnimales,
      ),
      GameInfo(
        id: 'relaciona',
        title: 'Relaciona palabras',
        subtitle: 'Une cada palabra con su pareja',
        emoji: '🔗',
        color: Color(0xFFFFD36B),
        colorEnd: Color(0xFFFF8A00),
        route: AppRoutes.juegoRelaciona,
      ),
      GameInfo(
        id: 'verdadero_falso',
        title: 'Verdadero o falso',
        subtitle: '¿Es cierto lo que dice?',
        emoji: '🤔',
        color: Color(0xFFFF9FB5),
        colorEnd: Color(0xFFE5484D),
        route: AppRoutes.juegoVF,
      ),
    ],
  );
}