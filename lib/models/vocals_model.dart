import 'package:flutter/material.dart';

import '../core/constants/app_assets.dart';
import 'text_common_model.dart';

/// Un tipo de vocal (botón de fieltro del menú).
class CategoryVocal {
  const CategoryVocal({
    required this.id,
    required this.nombre,
    required this.imagen,
    required this.colorTexto,
    required this.colorRespaldo,
    required this.carpetaAudio,
  });

  final String id;
  final String nombre;

  /// Imagen del botón (sin texto). Si falta, se dibuja con [colorRespaldo].
  final String imagen;

  /// Color de la letra, según lo claro u oscuro que sea el botón.
  final Color colorTexto;

  /// Color usado mientras no exista la imagen.
  final Color colorRespaldo;

  /// Subcarpeta con los audios de esta categoría.
  final String carpetaAudio;

  String get rutaAudio => 'assets/audio/$carpetaAudio/';
}

/// Modelo de la pantalla del módulo de vocales.
class VocalsModel {
  const VocalsModel({
    required this.titulo,
    required this.textos,
    required this.categorias,
  });

  final String titulo;
  final TextCommon textos;
  final List<CategoryVocal> categorias;

  static const _cafe = Color(0xFF4A2C17);

  // El orden sigue el diseño: se lee por filas, de izquierda a derecha.
  static const predeterminado = VocalsModel(
    titulo: 'Las vocales',
    textos: TextCommon.predeterminado,
    categorias: [
      CategoryVocal(
        id: 'sencillas',
        nombre: 'Vocales sencillas',
        imagen: AppAssets.vocalesSencillas,
        colorTexto: _cafe,
        colorRespaldo: Color(0xFFA97C5A),
        carpetaAudio: 'vocals/sencillas',
      ),
      CategoryVocal(
        id: 'largas',
        nombre: 'Vocales largas',
        imagen: AppAssets.vocalesLargas,
        colorTexto: _cafe,
        colorRespaldo: Color(0xFFFFC928),
        carpetaAudio: 'vocals/largas',
      ),
      CategoryVocal(
        id: 'nasales_alargadas',
        nombre: 'Vocales nasales alargadas',
        imagen: AppAssets.vocalesNasalesAlargadas,
        colorTexto: Colors.white,
        colorRespaldo: Color(0xFF1F5FBF),
        carpetaAudio: 'vocals/nasales_alargadas',
      ),
      CategoryVocal(
        id: 'nasales',
        nombre: 'Vocales nasales',
        imagen: AppAssets.vocalesNasales,
        colorTexto: _cafe,
        colorRespaldo: Color(0xFFC3A9F0),
        carpetaAudio: 'vocals/nasales',
      ),
      CategoryVocal(
        id: 'nasales_interruptas',
        nombre: 'Vocales nasales interruptas',
        imagen: AppAssets.vocalesNasalesInterruptas,
        colorTexto: _cafe,
        colorRespaldo: Color(0xFFF2639F),
        carpetaAudio: 'vocals/nasales_interruptas',
      ),
      CategoryVocal(
        id: 'interruptas',
        nombre: 'Vocales interruptas',
        imagen: AppAssets.vocalesInterruptas,
        colorTexto: _cafe,
        colorRespaldo: Color(0xFFF6EBD3),
        carpetaAudio: 'vocals/interruptas',
      ),
      CategoryVocal(
        id: 'nasales_aspiradas',
        nombre: 'Vocales nasales aspiradas',
        imagen: AppAssets.vocalesNasalesAspiradas,
        colorTexto: _cafe,
        colorRespaldo: Color(0xFF3EC6E0),
        carpetaAudio: 'vocals/nasales_aspiradas',
      ),
      CategoryVocal(
        id: 'aspiradas',
        nombre: 'Vocales aspiradas',
        imagen: AppAssets.vocalesAspiradas,
        colorTexto: _cafe,
        colorRespaldo: Color(0xFF8EE04A),
        carpetaAudio: 'vocals/aspiradas',
      ),
    ],
  );
}