import 'dart:async';

import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';

/// Base de los controladores de juegos: navegación común y un temporizador
/// de "una sola acción pendiente" que se cancela al salir.
abstract class GameController extends ChangeNotifier {
  bool _disposed = false;
  Timer? _pending;

  /// Ejecuta [action] después de [delay]. Reemplaza cualquier acción pendiente.
  void schedule(Duration delay, VoidCallback action) {
    _pending?.cancel();
    _pending = Timer(delay, () {
      if (!_disposed) action();
    });
  }

  void cancelScheduled() {
    _pending?.cancel();
    _pending = null;
  }

  /// Notifica a la vista, salvo que el controlador ya se haya liberado.
  void refresh() {
    if (!_disposed) notifyListeners();
  }

  void back(BuildContext context) => AppNavigation.volver(context);
  void goHome(BuildContext context) => AppNavigation.irAlHome(context);
  Future<void> closeApp() => AppNavigation.cerrarAplicacion();

  @override
  void dispose() {
    _disposed = true;
    _pending?.cancel();
    super.dispose();
  }
}