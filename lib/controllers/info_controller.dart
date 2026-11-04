import 'package:flutter/material.dart';

import '../models/info_model.dart';

/// Controlador de la pantalla de información.
/// Expone el modelo y guarda qué sección está seleccionada.
class InfoController extends ChangeNotifier {
  InfoController({InfoModel model = InfoModel.predeterminado})
      : _model = model;

  final InfoModel _model;
  InfoSeccion _seccionActual = InfoSeccion.funcion;

  InfoModel get model => _model;
  InfoSeccion get seccionActual => _seccionActual;

  void seleccionar(InfoSeccion seccion) {
    if (seccion == _seccionActual) return;
    _seccionActual = seccion;
    notifyListeners();
  }

  void volver(BuildContext context) {
    Navigator.of(context).pop();
  }
}