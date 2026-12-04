import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/animals_model.dart';
import '../services/audio_service.dart';

/// Controlador de los animales: animal actual, navegación y sonido.
class AnimalsController extends ChangeNotifier {
  /// Si no se pasa [audio], usa su propio reproductor y lo libera al salir.
  AnimalsController({AnimalsModel? model, AudioService? audio})
      : model = model ?? AnimalsModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final AnimalsModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  int _index = 0;

  int get index => _index;
  int get total => model.total;
  Animal get current => model.animals[_index];
  bool get hasPrevious => _index > 0;
  bool get hasNext => _index < total - 1;

  void next() {
    if (hasNext) _goTo(_index + 1);
  }

  void previous() {
    if (hasPrevious) _goTo(_index - 1);
  }

  /// Salta a un animal concreto (puntos de avance).
  void goTo(int i) {
    if (i < 0 || i >= total || i == _index) return;
    _goTo(i);
  }

  void _goTo(int i) {
    _index = i;
    _audio.detener(); // el sonido anterior no debe seguir sonando
    notifyListeners();
  }

  /// Imagen, ficha del emoji y botón ESCUCHAR.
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