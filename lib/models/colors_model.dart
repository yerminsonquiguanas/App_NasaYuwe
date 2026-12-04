import 'package:flutter/material.dart';

import 'text_common_model.dart';

/// Un color con su nombre en Nasa Yuwe, su significado en español, su sonido y un emoji representativo.
class ColorItem {
  const ColorItem({
    required this.word,
    required this.meaning,
    required this.audio,
    required this.color,
    required this.emoji,
  });

  final String word;
  final String meaning;
  final String audio;
  final Color color;
  final String emoji;
}

/// Modelo de la pantalla de colores: textos y datos, sin lógica.
class ColorsModel {
  const ColorsModel({
    required this.title,
    required this.common,
    required this.listenLabel,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.items,
  });

  final String title;
  final TextCommon common;
  final String listenLabel;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final List<ColorItem> items;

  static final predeterminado = _build();

  static ColorsModel _build() {
    const audioRoot = 'assets/audio/colors';

    return const ColorsModel(
      title: 'Los Colores',
      common: TextCommon.predeterminado,
      listenLabel: 'ESCUCHAR',
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar la aplicación',
      items: [
        ColorItem(
          word: 'Sxkitx',
          meaning: 'Amarillo',
          audio: '$audioRoot/color_amarillo.mp3',
          color: Color(0xFFFFD54F), // Amarillo
          emoji: '🍌', // Plátano
        ),
        ColorItem(
          word: 'Ẽeçem',
          meaning: 'Azul',
          audio: '$audioRoot/color_azul.mp3',
          color: Color(0xFF64B5F6), // Azul
          emoji: '🫐', // Arándano
        ),
        ColorItem(
          word: 'Beh',
          meaning: 'Rojo',
          audio: '$audioRoot/color_rojo.mp3',
          color: Color(0xFFE57373), // Rojo
          emoji: '🍎', // Manzana
        ),
        ColorItem(
          word: 'Çeenx',
          meaning: 'Verde',
          audio: '$audioRoot/color_verde.mp3',
          color: Color(0xFF81C784), // Verde
          emoji: '🍏', // Manzana verde
        ),
        ColorItem(
          word: 'Tuhme',
          meaning: 'Gris',
          audio: '$audioRoot/color_gris.mp3',
          color: Color(0xFFBDBDBD), // Gris
          emoji: '𓃰', // Elefante
        ),
        ColorItem(
          word: 'Khũçx',
          meaning: 'Negro',
          audio: '$audioRoot/color_negro.mp3',
          color: Color.fromARGB(255, 0, 0, 0), // Negro
          emoji: '🦇', // Murciélago
        ),
        ColorItem(
          word: 'Lem',
          meaning: 'Naranja',
          audio: '$audioRoot/color_naranja.mp3',
          color: Color(0xFFFFB74D), // Naranja
          emoji: '🍊', // Naranja
        ),
        ColorItem(
          word: "Ka'k Kite",
          meaning: 'Morado',
          audio: '$audioRoot/color_morado.mp3',
          color: Color(0xFFBA68C8), // Morado
          emoji: '🍇', // Uvas
        ),
        ColorItem(
          word: "Wa'k",
          meaning: 'Marrón',
          audio: '$audioRoot/color_marron.mp3',
          color: Color(0xFFA1887F), // Marrón
          emoji: '🍫', // Chocolate
        ),
        ColorItem(
          word: 'Çxihme',
          meaning: 'Blanco',
          audio: '$audioRoot/color_blanco.mp3',
          color: Color(0xFFF5F5F5), // Blanco
          emoji: '🥛', // Vaso de leche
        ),
        ColorItem(
          word: "Be'çxa",
          meaning: 'Rosado',
          audio: '$audioRoot/color_rosado.mp3',
          color: Color(0xFFF48FB1), // Rosado
          emoji: '🌸', // Flor
        ),
      ],
    );
  }
}