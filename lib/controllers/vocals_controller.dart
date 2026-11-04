import 'package:flutter/material.dart';

import '../core/constants/app_routes.dart';
import '../core/navigation/app_navigation.dart';
import '../models/vocals_model.dart';

/// Controlador del menú de vocales: expone el modelo y resuelve la navegación.
class VocalsController extends ChangeNotifier {
  VocalsController({VocalsModel model = VocalsModel.predeterminado})
      : _model = model;

  final VocalsModel _model;

  VocalsModel get model => _model;

  /// Abre la pantalla de la categoría elegida (se construye en el siguiente paso).
  void abrirCategoria(BuildContext context, CategoryVocal categoria) {
    Navigator.of(context)
        .pushNamed(AppRoutes.vocalesDetalle, arguments: categoria);
  }

  void volver(BuildContext context) => AppNavigation.volver(context);

  void irAlInicio(BuildContext context) => AppNavigation.irAlHome(context);

  Future<void> cerrarApp() => AppNavigation.cerrarAplicacion();
}