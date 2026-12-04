import 'package:flutter/material.dart';
import '../models/stories_model.dart';
import '../services/audio_service.dart';
import '../core/navigation/app_navigation.dart';

class StoriesController extends ChangeNotifier {
  StoriesController({StoriesModel? model, AudioService? audio})
      : model = model ?? StoriesModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final StoriesModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  int _currentStoryIndex = -1; // -1 significa que estamos en la lista de cuentos
  bool _isSpanish = true; // true = Español, false = Nasa Yuwe

  bool get isInList => _currentStoryIndex == -1;
  Story get currentStory => model.stories[_currentStoryIndex];
  bool get isSpanish => _isSpanish;

  // Navegación
  void openStory(int index) {
    if (index < 0 || index >= model.stories.length) return;
    _currentStoryIndex = index;
    _isSpanish = true; // Reiniciar a español por defecto
    notifyListeners();
  }

  void closeStory() {
    _currentStoryIndex = -1;
    _audio.detener();
    notifyListeners();
  }

  // Cambiar pestaña
  void setTab(bool spanish) {
    _isSpanish = spanish;
    notifyListeners();
  }

  // Reproducir audio
  Future<void> playAudio() async {
    final path = _isSpanish ? currentStory.audioSpanish : currentStory.audioNasa;
    await _audio.reproducir(path);
  }

  // Navegación de la app
  void back(BuildContext context) {
    if (isInList) {
      AppNavigation.volver(context);
    } else {
      closeStory();
    }
  }

  void goHome(BuildContext context) => AppNavigation.irAlHome(context);
  Future<void> closeApp() => AppNavigation.cerrarAplicacion();

  @override
  void dispose() {
    if (_ownsAudio) _audio.dispose();
    super.dispose();
  }
}