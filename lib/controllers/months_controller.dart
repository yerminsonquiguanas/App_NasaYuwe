import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/months_model.dart';
import '../services/audio_service.dart';

/// Controlador de los meses: recuerda el mes tocado y reproduce su sonido.
class MonthsController extends ChangeNotifier {
  /// Si no se pasa [audio], usa su propio reproductor y lo libera al salir.
  MonthsController({MonthsModel? model, AudioService? audio})
      : model = model ?? MonthsModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final MonthsModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  int? _selected;

  /// Número del último mes tocado (null si aún no se ha tocado ninguno).
  int? get selectedNumber => _selected;

  /// Resalta el mes y reproduce su audio. Tocarlo otra vez lo repite.
  Future<void> select(Month month) async {
    _selected = month.number;
    notifyListeners();
    await _audio.reproducir(month.audio);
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