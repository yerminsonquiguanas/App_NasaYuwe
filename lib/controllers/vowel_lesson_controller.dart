import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/vowel_lesson_model.dart';
import '../services/audio_service.dart';

/// Controlador de una lección de vocales: ejemplo actual, sonidos y navegación.
class VowelLessonController extends ChangeNotifier {
  /// Si no se pasa [audio], la lección usa su propio reproductor y lo libera
  /// al salir (así no interfiere con el sonido de bienvenida del Home).
  VowelLessonController({required this.model, AudioService? audio})
      : _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final VowelLessonModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  int _index = 0;

  int get index => _index;
  int get total => model.examples.length;
  VowelExample get current => model.examples[_index];
  VowelLetter get currentVowel => model.vowelOf(current.vowel);
  bool get hasPrevious => _index > 0;
  bool get hasNext => _index < total - 1;

  void next() {
    if (hasNext) _goTo(_index + 1);
  }

  void previous() {
    if (hasPrevious) _goTo(_index - 1);
  }

  /// Salta a un ejemplo concreto (puntos de progreso).
  void goTo(int i) {
    if (i < 0 || i >= total || i == _index) return;
    _goTo(i);
  }

  void _goTo(int i) {
    _index = i;
    _audio.detener(); // el sonido anterior no debe seguir sonando
    notifyListeners();
  }

  /// Botón de vocal: suena la vocal y, si el ejemplo actual es de otra
  /// vocal, salta al primer ejemplo de la tocada.
  void selectVowel(VowelLetter vowel) {
    playVowel(vowel);
  }

  Future<void> playVowel(VowelLetter vowel) => _audio.reproducir(vowel.audio);

  /// Imagen y botón ESCUCHAR.
  Future<void> playWord() => _audio.reproducir(current.audio);

  void back(BuildContext context) => AppNavigation.volver(context);
  void goHome(BuildContext context) => AppNavigation.irAlHome(context);
  Future<void> closeApp() => AppNavigation.cerrarAplicacion();

  @override
  void dispose() {
    if (_ownsAudio) _audio.dispose();
    super.dispose();
  }
}