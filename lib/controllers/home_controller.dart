import 'package:flutter/material.dart';

import '../core/constants/app_assets.dart';
import '../core/constants/app_routes.dart';
import '../models/home_model.dart';
import '../services/audio_service.dart';

/// Controlador de la pantalla Home.
/// Expone el modelo, resuelve la navegación y dispara el sonido de bienvenida.
class HomeController extends ChangeNotifier {
  HomeController({
    required AudioService audio,
    HomeModel model = HomeModel.predeterminado,
  })  : _audio = audio,
        _model = model;

  final AudioService _audio;
  final HomeModel _model;

  HomeModel get model => _model;

  /// Sonido de bienvenida: suena una vez cada vez que se entra al Home.
  Future<void> reproducirBienvenida() =>
      _audio.reproducir(AppAssets.audioBienvenida);

  /// Se corta si el usuario sale de la pantalla mientras suena.
  Future<void> detenerBienvenida() => _audio.detener();

  void abrirInfo(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.info);
  }

  void abrirChatbot(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.chatbot);
  }

  void abrirActividades(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.actividades);
  }
}