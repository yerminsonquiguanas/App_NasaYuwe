import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/colors_model.dart';
import '../services/audio_service.dart';

/// Controlador de los colores: color seleccionado y sonido.
class ColorsController extends ChangeNotifier {
  ColorsController({ColorsModel? model, AudioService? audio})
      : model = model ?? ColorsModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final ColorsModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  int _selected = 0;

  int get selectedIndex => _selected;
  ColorItem get current => model.items[_selected];

  /// Selecciona un color y reproduce su audio.
  Future<void> select(int index) async {
    if (index < 0 || index >= model.items.length) return;
    _selected = index;
    notifyListeners();
    await _audio.reproducir(current.audio);
  }

  /// Botón ESCUCHAR para repetir el audio actual.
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