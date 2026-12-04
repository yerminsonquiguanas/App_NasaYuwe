import 'package:flutter/material.dart';
import 'text_common_model.dart';

class DrawingModel {
  const DrawingModel({
    required this.title,
    required this.common,
    required this.backLabel,
    required this.homeLabel,
    required this.closeLabel,
    required this.newPageLabel,
    required this.brushLabel,
    required this.eraserLabel,
    required this.fillLabel,
    required this.saveLabel,
    required this.palette,
  });

  final String title;
  final TextCommon common;
  final String backLabel;
  final String homeLabel;
  final String closeLabel;
  final String newPageLabel;
  final String brushLabel;
  final String eraserLabel;
  final String fillLabel;
  final String saveLabel;
  final List<Color> palette;

  static final predeterminado = _build();

  static DrawingModel _build() {
    return const DrawingModel(
      title: 'Pinta y Dibuja',
      common: TextCommon.predeterminado,
      backLabel: 'Volver',
      homeLabel: 'Ir al inicio',
      closeLabel: 'Cerrar',
      newPageLabel: 'Nueva Hoja',
      brushLabel: 'Pincel',
      eraserLabel: 'Borrador',
      saveLabel: 'Guardar',
      fillLabel: 'Rellenar',
      palette: [
        Color(0xFFE53935),
        Color(0xFF1E88E5),
        Color(0xFF43A047),
        Color(0xFFFDD835),
        Color(0xFF8E24AA),
        Color(0xFFFB8C00),
        Color(0xFFF06292),
        Color(0xFF795548),
        Color(0xFF000000),
      ],
    );
  }
}