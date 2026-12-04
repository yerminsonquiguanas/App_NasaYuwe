import 'dart:math' as math;

import '../models/game_model_common.dart';
import '../models/match_game_model.dart';
import 'game_controller.dart';

/// Controlador de relacionar palabras: selección, aciertos, errores y resultado.
class MatchGameController extends GameController {
  MatchGameController({
    MatchGameModel? model,
    math.Random? random,
    this.wrongDelay = const Duration(milliseconds: 650),
  })  : model = model ?? MatchGameModel.predeterminado,
        _random = random ?? math.Random() {
    _start();
  }

  final MatchGameModel model;
  final math.Random _random;

  /// Cuánto se muestra el error en rojo antes de volver a empezar la pareja.
  final Duration wrongDelay;

  late List<MatchPair> _pairs;
  late List<String> _right;
  final Set<int> _matchedLeft = {};
  final Set<int> _matchedRight = {};
  int? _selLeft;
  int? _selRight;
  int? _wrongLeft;
  int? _wrongRight;
  int _wrongTick = 0;
  int _mistakes = 0;
  bool _locked = false;
  GameResult? _result;

  int get pairCount => _pairs.length;
  int get matchedCount => _matchedLeft.length;
  int get mistakes => _mistakes;

  /// Aumenta con cada error: la vista lo usa para hacer temblar las fichas.
  int get wrongTick => _wrongTick;
  GameResult? get result => _result;

  List<String> get leftLabels => [for (final p in _pairs) p.nasa];
  List<String> get rightLabels => _right;

  /// La respuesta correcta para la ficha izquierda [i].
  String answerFor(int i) => _pairs[i].spanish;

  TileState stateOfLeft(int i) {
    if (_matchedLeft.contains(i)) return TileState.matched;
    if (_wrongLeft == i) return TileState.wrong;
    if (_selLeft == i) return TileState.selected;
    return TileState.idle;
  }

  TileState stateOfRight(int j) {
    if (_matchedRight.contains(j)) return TileState.matched;
    if (_wrongRight == j) return TileState.wrong;
    if (_selRight == j) return TileState.selected;
    return TileState.idle;
  }

  void tapLeft(int i) {
    if (_locked || _result != null || _matchedLeft.contains(i)) return;
    _selLeft = _selLeft == i ? null : i;
    _evaluate();
    refresh();
  }

  void tapRight(int j) {
    if (_locked || _result != null || _matchedRight.contains(j)) return;
    _selRight = _selRight == j ? null : j;
    _evaluate();
    refresh();
  }

  void restart() {
    cancelScheduled();
    _start();
    refresh();
  }

  void _evaluate() {
    final l = _selLeft;
    final r = _selRight;
    if (l == null || r == null) return;

    if (_pairs[l].spanish == _right[r]) {
      _matchedLeft.add(l);
      _matchedRight.add(r);
      _selLeft = null;
      _selRight = null;
      if (_matchedLeft.length == _pairs.length) _finish();
    } else {
      _mistakes++;
      _wrongTick++;
      _wrongLeft = l;
      _wrongRight = r;
      _locked = true;
      schedule(wrongDelay, () {
        _wrongLeft = null;
        _wrongRight = null;
        _selLeft = null;
        _selRight = null;
        _locked = false;
        refresh();
      });
    }
  }

  void _finish() {
    final m = _mistakes;
    final stars = m == 0
        ? 5
        : m <= 2
            ? 4
            : m <= 4
                ? 3
                : m <= 7
                    ? 2
                    : 1;

    _result = GameResult(
      title: m == 0 ? '¡PERFECTO!' : '¡FELICIDADES!',
      scoreText: '${_pairs.length} parejas',
      message: m == 0
          ? 'Sin ningún error, ¡eres un experto!'
          : m == 1
              ? '¡Solo 1 error!'
              : '$m errores. ¡Puedes lograrlo con menos!',
      stars: stars,
      perfect: m == 0,
    );
  }

  void _start() {
    final all = [...model.pairs]..shuffle(_random);
    _pairs = all.take(math.min(model.roundSize, all.length)).toList();
    _right = [for (final p in _pairs) p.spanish]..shuffle(_random);

    _matchedLeft.clear();
    _matchedRight.clear();
    _selLeft = null;
    _selRight = null;
    _wrongLeft = null;
    _wrongRight = null;
    _wrongTick = 0;
    _mistakes = 0;
    _locked = false;
    _result = null;
  }
}