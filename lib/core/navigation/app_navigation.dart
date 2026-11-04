import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_routes.dart';

/// Acciones de navegación comunes a las pantallas del módulo.
class AppNavigation {
  AppNavigation._();

  /// Pantalla anterior. Si no la hay (p. ej. al recargar en la web),
  ///  lleva al inicio del módulo.
  
  static void volver(BuildContext context) {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacementNamed(AppRoutes.home);
    }
  }

  /// Va al home y descarta el resto del historial.
  static void irAlHome(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.home,
      (route) => false,
    );
  }

  /// Cierra la aplicación (Android). En navegador no tiene defecto.
  static Future<void> cerrarAplicacion() => SystemNavigator.pop();
}