import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../models/products_model.dart';
import '../services/audio_service.dart';

/// Controlador de los productos: producto actual, navegación y sonido.
class ProductsController extends ChangeNotifier {
  ProductsController({ProductsModel? model, AudioService? audio})
      : model = model ?? ProductsModel.predeterminado,
        _audio = audio ?? AudioService(),
        _ownsAudio = audio == null;

  final ProductsModel model;
  final AudioService _audio;
  final bool _ownsAudio;

  int _index = 0;

  int get index => _index;
  int get total => model.total;
  Product get current => model.products[_index];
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
    _audio.detener(); // Detiene el audio anterior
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