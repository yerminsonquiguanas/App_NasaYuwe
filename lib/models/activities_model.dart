import 'package:flutter/material.dart';

import 'activity_model.dart';

/// Modelo de la pantalla de actividades: textos y lista de módulos.
class ActivitiesModel {
  const ActivitiesModel({
    required this.titulo,
    required this.etiquetaVolver,
    required this.etiquetaCerrar,
    required this.tituloSalir,
    required this.mensajeSalir,
    required this.botonQuedarme,
    required this.botonSalir,
    required this.actividades,
  });

  final String titulo;
  final String etiquetaVolver;
  final String etiquetaCerrar;
  final String tituloSalir;
  final String mensajeSalir;
  final String botonQuedarme;
  final String botonSalir;
  final List<Activity> actividades;

  // Los colores vecinos (arriba/abajo/al lado) son siempre distintos
  // entre sí, para que cada tarjeta se reconozca de un vistazo.
  static const predeterminado = ActivitiesModel(
    titulo: 'Elige una actividad',
    etiquetaVolver: 'Volver al inicio',
    etiquetaCerrar: 'Cerrar la aplicación',
    tituloSalir: '¿Quieres salir?',
    mensajeSalir: 'Puedes volver cuando quieras. ¡Te esperamos!',
    botonQuedarme: 'Seguir aprendiendo',
    botonSalir: 'Salir',
    actividades: [
      // Fila 1
      Activity(
        id: 'vocales',
        nombre: 'Vocales',
        emojis: '👄🗣️🎤',
        color: Color(0xFFFF8A00),
        carpetaAudio: 'vocals',
      ),
      Activity(
        id: 'alfabeto',
        nombre: 'Alfabeto',
        emojis: '🔠🔤',
        color: Color(0xFF7ED321),
        carpetaAudio: 'alphabets',
      ),
      Activity(
        id: 'numeros',
        nombre: 'Números',
        emojis: '1️⃣2️⃣3️⃣',
        color: Color(0xFFFFD21F),
        carpetaAudio: 'numbers',
      ),
      Activity(
        id: 'colores',
        nombre: 'Colores',
        emojis: '🎨🖌️🌈',
        color: Color(0xFFFF4FA3),
        carpetaAudio: 'colors',
      ),
      Activity(
        id: 'familia',
        nombre: 'Familia',
        emojis: '👵👪👴',
        color: Color(0xFFA855F7),
        carpetaAudio: 'families',
      ),
      // Fila 2
      Activity(
        id: 'animales',
        nombre: 'Animales',
        emojis: '🦁🐘🦒',
        color: Color(0xFFFFB800),
        carpetaAudio: 'animals',
      ),
      Activity(
        id: 'plantas',
        nombre: 'Plantas',
        emojis: '🌿🌳🌺',
        color: Color(0xFF1B9E55),
        carpetaAudio: 'plants',
      ),
      Activity(
        id: 'productos',
        nombre: 'Productos',
        emojis: '🍎🧺🥕',
        color: Color(0xFFFF9A5C),
        carpetaAudio: 'products',
      ),
      Activity(
        id: 'utensilios',
        nombre: 'Utencilios de cocina',
        emojis: '🍴🥄🍳',
        color: Color(0xFFE0643C),
        carpetaAudio: 'tools',
      ),
      Activity(
        id: 'fases',
        nombre: 'Fases lunares',
        emojis: '🌔🌕🌖',
        color: Color(0xFFFF7EB6),
        carpetaAudio: 'health',
      ),
      // Fila 3
      Activity(
        id: 'meses',
        nombre: 'Meses',
        emojis: '📅🌸🍂',
        color: Color(0xFFFF5252),
        carpetaAudio: 'months',
      ),
      Activity(
        id: 'tiempos',
        nombre: 'Tiempos',
        emojis: '⏰☀️🌧️',
        color: Color(0xFF2E9BF5),
        carpetaAudio: 'times',
      ),
      Activity(
        id: 'dibujos',
        nombre: 'Aprendamos a dibujar',
        emojis: '🎨🖌️✏️',
        color: Color(0xFF1FC8E3),
        carpetaAudio: 'draw',
      ),
      Activity(
        id: 'juegos',
        nombre: 'Juegos',
        emojis: '🎮🧩🎲',
        color: Color(0xFF7C4DFF),
        carpetaAudio: 'games',
      ),
      Activity(
        id: 'cuentos',
        nombre: 'Cuentos',
        emojis: '📖✨🧚',
        color: Color(0xFFC95BD0),
        carpetaAudio: 'stories',
      ),
    ],
  );
}