import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/alphabet_model.dart';
import '../services/audio_service.dart';

/// Controlador del alfabeto: reproduce el sonido de la letra tocada y
/// recuerda cuál fue la última para resaltarla.
class AlphabetController extends ChangeNotifier {
  /// Si no se pasa [audio], usa su propio reproductor y lo libera al salir
  /// (así no interfiere con otros sonidos de la app).
  AlphabetController({AlphabetModel? model, AudioService? audio})
      : model = model ?? AlphabetModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final AlphabetModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  String? _selectedId;

  String? get selectedId => _selectedId;

  Future<void> play(AlphabetLetter letter) async {
    if (_selectedId != letter.id) {
      _selectedId = letter.id;
      notifyListeners();
    }
    await _audio.reproducir(letter.audio);
  }

  void back(BuildContext context) => AppNavigation.volver(context);
  void goHome(BuildContext context) => AppNavigation.irAlHome(context);
  Future<void> closeApp() => AppNavigation.cerrarAplicacion();

  @override
  void dispose() {
    if (_ownsAudio) _audio.dispose();
    super.dispose();
  }
}