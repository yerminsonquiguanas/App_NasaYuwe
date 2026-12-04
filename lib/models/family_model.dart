import 'package:flutter/material.dart';

import 'text_common_model.dart';

/// Un miembro de la familia con su nombre en Nasa Yuwe, Español, imagen y audio.
class FamilyItem {
  const FamilyItem({
    required this.word,
    required this.meaning,
    required this.audio,
    required this.image,
    required this.color, // Color del borde superior de la tarjeta
  });

  final String word;    // Nasa Yuwe
  final String meaning; // Español
  final String audio;
  final String image;
  final Color color;
}

/// Modelo de la pantalla de la familia.
class FamilyModel {
  const FamilyModel({
    required this.title,
    required this.common,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.items,
  });

  final String title;
  final TextCommon common;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final List<FamilyItem> items;

  static final predeterminado = _build();

  static FamilyModel _build() {
    const audioRoot = 'assets/audio/family';
    const imgRoot = 'assets/images/family';

    return const FamilyModel(
      title: 'La Familia',
      common: TextCommon.predeterminado,
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar la aplicación',
      items: [
        FamilyItem(
          word: 'Mama wala',
          meaning: 'Bisabuela',
          audio: '$audioRoot/familia_bisabuela.mp3',
          image: '$imgRoot/fam_bisabuela.jpg',
          color: Color(0xFFD32F2F), // Rojo
        ),
        FamilyItem(
          word: 'Tata wala',
          meaning: 'Bisabuelo',
          audio: '$audioRoot/familia_bisabuelo.mp3',
          image: '$imgRoot/fam_bisabuelo.jpg',
          color: Color(0xFFE64A19), // Naranja oscuro
        ),
        FamilyItem(
          word: "Nçhu'wa",
          meaning: 'Cuñada',
          audio: '$audioRoot/familia_cunada.mp3',
          image: '$imgRoot/fam_cunhada.jpg',
          color: Color(0xFFFBC02D), // Amarillo
        ),
        FamilyItem(
          word: "Nçu'm",
          meaning: 'Cuñado',
          audio: '$audioRoot/familia_cunado.mp3',
          image: '$imgRoot/fam_cunhado.jpg',
          color: Color(0xFF1976D2), // Azul
        ),
        FamilyItem(
          word: 'Niisa',
          meaning: 'Hija',
          audio: '$audioRoot/familia_hija.mp3',
          image: '$imgRoot/fam_hija.jpg',
          color: Color(0xFF7B1FA2), // Morado
        ),
        FamilyItem(
          word: "Nçxi'k",
          meaning: 'Hijo',
          audio: '$audioRoot/familia_hijo.mp3',
          image: '$imgRoot/fam_hijo.jpg',
          color: Color(0xFF388E3C), // Verde
        ),
        FamilyItem(
          word: 'Uma',
          meaning: 'Madre',
          audio: '$audioRoot/familia_madre.mp3',
          image: '$imgRoot/fam_madre.jpg',
          color: Color(0xFF8E24AA), // Morado oscuro
        ),
        FamilyItem(
          word: 'Tata',
          meaning: 'Padre',
          audio: '$audioRoot/familia_padre.mp3',
          image: '$imgRoot/fam_padre.jpg',
          color: Color(0xFF689F38), // Verde oliva
        ),
        FamilyItem(
          word: 'Pukakhe dxiy',
          meaning: 'Primo',
          audio: '$audioRoot/familia_primo.mp3',
          image: '$imgRoot/fam_primo.jpg',
          color: Color(0xFF0288D1), // Azul claro
        ),
        FamilyItem(
          word: "Pukakhe npe'sx",
          meaning: 'Prima',
          audio: '$audioRoot/familia_prima.mp3',
          image: '$imgRoot/fam_prima.jpg',
          color: Color(0xFFC2185B), // Rosado
        ),
        FamilyItem(
          word: "Nji'jjyüekwe",
          meaning: 'Tía',
          audio: '$audioRoot/familia_tia.mp3',
          image: '$imgRoot/fam_tia.jpg',
          color: Color(0xFF0097A7), // Turquesa
        ),
        FamilyItem(
          word: 'Kahka',
          meaning: 'Tío',
          audio: '$audioRoot/familia_tio.mp3',
          image: '$imgRoot/fam_tio.jpg',
          color: Color(0xFFF57C00), // Naranja
        ),
        FamilyItem(
          word: 'Malula',
          meaning: 'Abuela',
          audio: '$audioRoot/familia_abuela.mp3',
          image: '$imgRoot/fam_abuela.jpg',
          color: Color(0xFF43A047), // Verde
        ),
        FamilyItem(
          word: 'Tata luul',
          meaning: 'Abuelo',
          audio: '$audioRoot/familia_abuelo.mp3',
          image: '$imgRoot/fam_abuelo.jpg',
          color: Color(0xFF8D6E63), // Marrón
        ),
      ],
    );
  }
}