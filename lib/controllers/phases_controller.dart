import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/phases_model.dart';
import '../services/audio_service.dart';

/// Controlador de las fases lunares: navegación y sonido.
class MoonPhasesController extends ChangeNotifier {
  MoonPhasesController({MoonPhasesModel? model, AudioService? audio})
      : model = model ?? MoonPhasesModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final MoonPhasesModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  int _index = 0;

  int get index => _index;
  int get total => model.total;
  MoonPhase get current => model.phases[_index];
  bool get hasPrevious => _index > 0;
  bool get hasNext => _index < total - 1;

  void next() {
    if (hasNext) _goTo(_index + 1);
  }

  void previous() {
    if (hasPrevious) _goTo(_index - 1);
  }

  void goTo(int i) {
    if (i < 0 || i >= total || i == _index) return;
    _goTo(i);
  }

  void _goTo(int i) {
    _index = i;
    _audio.detener();
    notifyListeners();
  }

  Future<void> playCurrent() => _audio.reproducir(current.audio);

  void back(BuildContext context) => AppNavigation.volver(context);
  void goHome(BuildContext context) => AppNavigation.irAlHome(context);
  Future<void> closeApp() => AppNavigation.cerrarAplicacion();

  @override
  void dispose() {
    if (_ownsAudio) _audio.dispose();
    super.dispose();
  }
}