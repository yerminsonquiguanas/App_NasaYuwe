import 'package:flutter/material.dart';

import '../models/games_model.dart';
import 'game_controller.dart';

/// Controlador del menú de juegos: abre el juego elegido.
class GamesController extends GameController {
  GamesController({GamesModel? model})
      : model = model ?? GamesModel.predeterminado;

  final GamesModel model;

  void open(BuildContext context, GameInfo game) {
    Navigator.of(context).pushNamed(game.route);
  }
}