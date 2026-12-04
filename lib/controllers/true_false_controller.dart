import 'dart:math' as math;

import '../models/game_model_common.dart';
import '../models/true_false_model.dart';
import 'game_controller.dart';

/// Controlador de verdadero o falso: rondas, puntaje y resultado.
class TrueFalseController extends GameController {
  TrueFalseController({
    TrueFalseModel? model,
    math.Random? random,
    this.feedbackDelay = const Duration(milliseconds: 1100),
  })  : model = model ?? TrueFalseModel.predeterminado,
        _random = random ?? math.Random() {
    _start();
  }

  final TrueFalseModel model;
  final math.Random _random;
  final Duration feedbackDelay;

  late List<TfStatement> _questions;
  int _round = 0;
  int _score = 0;
  bool? _picked;
  GameResult? _result;

  int get total => _questions.length;
  int get roundNumber => math.min(_round + 1, total);
  int get score => _score;
  TfStatement get current => _questions[math.min(_round, total - 1)];
  bool? get picked => _picked;
  bool get isCorrect => _picked == current.answer;
  GameResult? get result => _result;

  AnswerState stateOf(bool value) {
    if (_picked == null) return AnswerState.idle;
    if (value == current.answer) return AnswerState.correct;
    if (value == _picked) return AnswerState.wrong;
    return AnswerState.dimmed;
  }

  void answer(bool value) {
    if (_picked != null || _result != null) return;
    _picked = value;
    if (value == current.answer) _score++;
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
    }
    refresh();
  }

  void _start() {
    final pool = [...model.statements]..shuffle(_random);
    _questions = pool.take(math.min(model.rounds, pool.length)).toList();
    _round = 0;
    _score = 0;
    _picked = null;
    _result = null;
  }
}