import 'package:flutter/material.dart';

import '../core/constants/app_routes.dart';
import '../models/start_model.dart';

/// Controlador de la pantalla de inicio.
/// Expone el modelo a la vista y mantiene la lógica de navegación.
class StartController extends ChangeNotifier {
  StartController({StartModel model = StartModel.predeterminado})
      : _model = model;

  final StartModel _model;

  StartModel get model => _model;

  /// Reemplaza la pantalla de inicio por el home (no se puede volver atrás).
  void iniciar(BuildContext context) {
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }
}