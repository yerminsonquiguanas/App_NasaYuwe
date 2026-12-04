import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/utensils_model.dart';
import '../services/audio_service.dart';

/// Controlador de los utensilios: navegación y sonido.
class UtensilsController extends ChangeNotifier {
  UtensilsController({UtensilsModel? model, AudioService? audio})
      : model = model ?? UtensilsModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  /// Modelo de la pantalla de utensilios.
  /// Contiene los textos, la lista de utensilios y sus audios.
  final UtensilsModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  int _index = 0;

  int get index => _index;
  int get total => model.total;
  Utensil get current => model.utensils[_index];
  bool get hasPrevious => _index > 0;
  bool get hasNext => _index < total - 1;

  void next() {
    if (hasNext) _goTo(_index + 1); // Avanza al siguiente utensilio, si hay.
  }

  void previous() {
    if (hasPrevious) _goTo(_index - 1); // Retrocede al utensilio anterior, si hay.
  }

  void goTo(int i) {
    if (i < 0 || i >= total || i == _index) return; // Ignora índices fuera de rango o el mismo índice.
    _goTo(i);
  }

  void _goTo(int i) {
    _index = i;
    _audio.detener();
    notifyListeners();
  }

  Future<void> playCurrent() => _audio.reproducir(current.audio); // Reproduce el audio del utensilio actual.

  void back(BuildContext context) => AppNavigation.volver(context);
  void goHome(BuildContext context) => AppNavigation.irAlHome(context);
  Future<void> closeApp() => AppNavigation.cerrarAplicacion();

  @override
  void dispose() {
    if (_ownsAudio) _audio.dispose();
    super.dispose();
  }
}