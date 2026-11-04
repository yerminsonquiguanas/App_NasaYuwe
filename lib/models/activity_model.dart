import 'package:flutter/material.dart';

/// Una actividad (módulo) de aprendizaje del menú.
class Activity {
  const Activity({
    required this.id,
    required this.nombre,
    required this.emojis,
    required this.color,
    required this.carpetaAudio,
    this.imagen,
  });

  final String id;
  final String nombre;

  /// Ilustración provisional hecha con emojis.
  final String emojis;

  /// Color principal de la tarjeta.
  final Color color;

  /// Subcarpeta dentro de assets/audio/ con los sonidos del módulo.
  final String carpetaAudio;

  /// Ilustración propia (opcional), p. ej. 'assets/images/actividades/animales.png'.
  /// Si no existe o falla, se muestran los [emojis].
  final String? imagen;

  String get rutaAudio => 'assets/audio/$carpetaAudio/';
}