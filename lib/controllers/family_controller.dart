import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/family_model.dart';
import '../services/audio_service.dart';

/// Controlador de la familia.
class FamilyController extends ChangeNotifier {
  FamilyController({FamilyModel? model, AudioService? audio})
      : model = model ?? FamilyModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final FamilyModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  // No hay selección fija obligatoria, pero podemos guardar el último para feedback
  int _lastPlayed = -1;
  int get lastPlayedIndex => _lastPlayed;

  /// Reproduce el audio de un miembro específico.
  Future<void> playItem(int index) async {
    if (index < 0 || index >= model.items.length) return;
    _lastPlayed = index;
    notifyListeners();
    await _audio.reproducir(model.items[index].audio);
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