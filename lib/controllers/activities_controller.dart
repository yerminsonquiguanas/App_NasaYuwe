import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_routes.dart';
import '../models/activity_model.dart';
import '../models/activities_model.dart';

/// Controlador del menú de actividades: expone el modelo y resuelve
/// la navegación (abrir módulo, volver al home, cerrar la app).
class ActivitiesController extends ChangeNotifier {
  ActivitiesController({
    ActivitiesModel model = ActivitiesModel.predeterminado,
  }) : _model = model;

  final ActivitiesModel _model;

  ActivitiesModel get model => _model;
  List<Activity> get actividades => _model.actividades;
  static const _rutasPropias = {
    'vocales': AppRoutes.vocales,
    'alfabeto': AppRoutes.alfabeto,
    'numeros': AppRoutes.numeros,
    'colores': AppRoutes.colores,
    'familia': AppRoutes.familia,
    'animales': AppRoutes.animales,
    'plantas': AppRoutes.plantas,
    'productos': AppRoutes.productos,
    'utensilios': AppRoutes.utensilios,
    'fases': AppRoutes.fases,
    'meses': AppRoutes.meses,
    'tiempos': AppRoutes.tiempos,
    'cuentos': AppRoutes.cuentos,
    'juegos': AppRoutes.juegos,
    'dibujos': AppRoutes.dibujos,
  };

  /// Abre el módulo elegido, pasándole la actividad como argumento.
  void abrir(BuildContext context, Activity actividad) {
    final ruta = _rutasPropias[actividad.id] ?? AppRoutes.module;
    Navigator.of(context).pushNamed(ruta, arguments: actividad);
  }

  /// Vuelve al Home. Si no hay pantalla anterior (por ejemplo, al recargar
  /// la página en la web), lo abre en su lugar.
  void volverAlHome(BuildContext context) {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacementNamed(AppRoutes.home);
    }
  }

  /// Cierra la aplicación (Android). En navegador no tiene efecto.
  Future<void> cerrarApp() => SystemNavigator.pop();
}