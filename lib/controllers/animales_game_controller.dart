import 'dart:math' as math;

import '../models/animals_game_model.dart';
import '../models/game_model_common.dart';
import 'game_controller.dart';

/// Controlador del juego de animales: rondas, opciones, puntaje y resultado.
class AnimalsGameController extends GameController {
  AnimalsGameController({
    AnimalsGameModel? model,
    math.Random? random,
    this.feedbackDelay = const Duration(milliseconds: 1100),
  })  : model = model ?? AnimalsGameModel.predeterminado,
        _random = random ?? math.Random() {
    _start();
  }

  final AnimalsGameModel model;
  final math.Random _random;

  /// Cuánto se muestra el "correcto/incorrecto" antes de pasar a la siguiente.
  final Duration feedbackDelay;

  late List<GameAnimal> _questions;
  List<String> _options = const [];
  int _round = 0;
  int _score = 0;
  String? _picked;
  GameResult? _result;

  int get total => _questions.length;
  int get roundNumber => math.min(_round + 1, total);
  int get score => _score;
  GameAnimal get current => _questions[math.min(_round, total - 1)];
  List<String> get options => _options;
  String? get picked => _picked;
  bool get isCorrect => _picked == current.name;
  GameResult? get result => _result;

  AnswerState stateOf(String option) {
    if (_picked == null) return AnswerState.idle;
    if (option == current.name) return AnswerState.correct;
    if (option == _picked) return AnswerState.wrong;
    return AnswerState.dimmed;
  }

  void answer(String option) {
    if (_picked != null || _result != null) return;
    _picked = option;
    if (option == current.name) _score++;
    refresh();
    schedule(feedbackDelay, _next);
  }

  void restart() {
    cancelScheduled();
    _start();
    refresh();
  }

  void _next() {
    _picked = null;
    _round++;
    if (_round >= total) {
      _result = GameResult.fromScore(_score, total);
    } else {
      _buildOptions();
    }
    refresh();
  }

  void _start() {
    final pool = [...model.animals]..shuffle(_random);
    _questions = pool.take(math.min(model.rounds, pool.length)).toList();
    _round = 0;
    _score = 0;
    _picked = null;
    _result = null;
    _buildOptions();
  }

  /// La respuesta correcta y dos nombres incorrectos, en orden aleatorio.
  void _buildOptions() {
    final correct = current.name;
    final distractors = model.namePool.where((n) => n != correct).toList()
      ..shuffle(_random);
    _options = [correct, ...distractors.take(2)]..shuffle(_random);
  }
}