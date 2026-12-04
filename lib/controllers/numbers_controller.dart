import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/numbers_model.dart';
import '../services/audio_service.dart';

/// Controlador de los números: pestaña activa, número seleccionado y sonido.
class NumbersController extends ChangeNotifier {
  /// Si no se pasa [audio], usa su propio reproductor y lo libera al salir.
  NumbersController({NumbersModel? model, AudioService? audio})
      : model = model ?? NumbersModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final NumbersModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  int _tab = 0;
  int _selected = 0;

  int get tabIndex => _tab;
  int get selectedIndex => _selected;
  NumberSection get section => model.sections[_tab];
  NumberItem get current => section.items[_selected];

  /// Cambia de pestaña (1–20, decenas, centenas) y vuelve al primer número.
  void selectTab(int index) {
    if (index == _tab || index < 0 || index >= model.sections.length) return;
    _tab = index;
    _selected = 0;
    _audio.detener(); // el sonido anterior no debe seguir sonando
    notifyListeners();
  }

  /// Selecciona un número de la pestaña actual y lo reproduce.
  Future<void> select(int index) async {
    if (index < 0 || index >= section.items.length) return;
    _selected = index;
    notifyListeners();
    await _audio.reproducir(current.audio);
  }

  /// Botón ESCUCHAR.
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