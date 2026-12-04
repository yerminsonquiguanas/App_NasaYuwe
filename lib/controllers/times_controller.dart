import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/times_model.dart';
import '../services/audio_service.dart';

/// Controlador de los tiempos: grupo (pestaña) activo, último tiempo tocado
/// y sonido.
class TimesController extends ChangeNotifier {
  /// Si no se pasa [audio], usa su propio reproductor y lo libera al salir.
  TimesController({TimesModel? model, AudioService? audio})
      : model = model ?? TimesModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final TimesModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  int _groupIndex = 0;
  String? _selectedId;

  int get groupIndex => _groupIndex;
  TimeGroup get group => model.groups[_groupIndex];

  /// Id del último tiempo tocado (null si aún no se ha tocado ninguno).
  String? get selectedId => _selectedId;

  /// Cambia de pestaña. Limpia la selección y corta el sonido en curso.
  void selectGroup(int index) {
    if (index == _groupIndex || index < 0 || index >= model.groups.length) {
      return;
    }
    _groupIndex = index;
    _selectedId = null;
    _audio.detener();
    notifyListeners();
  }

  /// Resalta el tiempo y reproduce su audio. Tocarlo otra vez lo repite.
  Future<void> select(TimeItem item) async {
    _selectedId = item.id;
    notifyListeners();
    await _audio.reproducir(item.audio);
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