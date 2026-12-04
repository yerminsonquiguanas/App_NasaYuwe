import 'dart:async';
import 'dart:math' as math;

import '../models/game_model_common.dart';
import '../models/word_search_model.dart';
import 'game_controller.dart';

/// Una palabra colocada en la cuadrícula (en mayúsculas) y sus celdas.
class WordPlacement {
  const WordPlacement(this.word, this.cells);

  final String word;
  final List<int> cells;
}

/// Controlador de la sopa de letras: genera el tablero, interpreta la
/// selección con el dedo, lleva el tiempo y da pistas.
///
/// Las celdas se numeran por filas: celda = fila * tamaño + columna.
class WordSearchController extends GameController {
  WordSearchController({
    WordSearchModel? model,
    math.Random? random,
    bool startTimer = true,
  })  : model = model ?? WordSearchModel.predeterminado,
        _random = random ?? math.Random(),
        _useTimer = startTimer {
    _newGame();
    if (_useTimer) _startTimer();
  }

  final WordSearchModel model;
  final math.Random _random;
  final bool _useTimer;

  // Direcciones permitidas: horizontal, vertical y diagonal hacia abajo.
  static const _dirs = [
    [0, 1],
    [1, 0],
    [1, 1],
  ];

  late List<String> _grid;
  late List<WordPlacement> _placements;
  final List<String> _found = [];
  final Map<int, int> _cellColor = {};
  List<int> _selection = [];
  int? _anchor;
  int? _hintCell;
  String? _message;
  bool _messageGood = false;
  int _seconds = 0;
  Timer? _ticker;
  GameResult? _result;

  // --- Lectura ---------------------------------------------------------------
  int get size => model.size;
  String letterAt(int cell) => _grid[cell];
  List<WordPlacement> get placements => List.unmodifiable(_placements);
  int get total => _placements.length;
  int get foundCount => _found.length;
  bool isFound(String word) => _found.contains(word.toUpperCase());

  /// Posición (0, 1, 2...) en que se encontró la palabra: sirve para su color.
  int? foundColorIndex(String word) {
    final i = _found.indexOf(word.toUpperCase());
    return i < 0 ? null : i;
  }

  /// Color de una celda ya encontrada (null si no pertenece a una palabra).
  int? cellColorIndex(int cell) => _cellColor[cell];
  bool isSelected(int cell) => _selection.contains(cell);
  int? get hintCell => _hintCell;
  String? get message => _message;
  bool get messageGood => _messageGood;
  int get seconds => _seconds;
  GameResult? get result => _result;

  String get timeText {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // --- Selección con el dedo ---------------------------------------------------

  /// Celdas de la línea recta que va de [a] a [b]. Si el dedo se sale de una
  /// línea (horizontal, vertical o diagonal), se ajusta a la más cercana.
  List<int> lineBetween(int a, int b) {
    final n = model.size;
    final r0 = a ~/ n;
    final c0 = a % n;
    final dr = b ~/ n - r0;
    final dc = b % n - c0;
    final adr = dr.abs();
    final adc = dc.abs();

    if (adr == 0 && adc == 0) return [a];

    int sr;
    int sc;
    int len;
    if (adr * 2 < adc) {
      sr = 0;
      sc = dc.sign;
      len = adc + 1;
    } else if (adc * 2 < adr) {
      sr = dr.sign;
      sc = 0;
      len = adr + 1;
    } else {
      sr = dr.sign;
      sc = dc.sign;
      len = math.min(adr, adc) + 1;
    }

    return [
      for (var i = 0; i < len; i++) (r0 + sr * i) * n + (c0 + sc * i),
    ];
  }

  void startSelection(int cell) {
    if (_result != null) return;
    _anchor = cell;
    _selection = [cell];
    _message = null;
    _hintCell = null;
    refresh();
  }

  void updateSelection(int cell) {
    final a = _anchor;
    if (a == null || _result != null) return;
    final line = lineBetween(a, cell);
    if (_sameLine(line, _selection)) return;
    _selection = line;
    refresh();
  }

  /// Al soltar el dedo se comprueba la palabra (en cualquier sentido).
  void endSelection() {
    final a = _anchor;
    _anchor = null;
    if (a == null) return;

    final sel = _selection;
    _selection = [];

    if (sel.length < 2) {
      refresh();
      return;
    }

    final text = sel.map((i) => _grid[i]).join();
    final reversed = text.split('').reversed.join();

    WordPlacement? hit;
    for (final p in _placements) {
      if (_found.contains(p.word)) continue;
      if (p.word == text || p.word == reversed) {
        hit = p;
        break;
      }
    }

    if (hit != null) {
      _markFound(hit.word, sel);
    } else {
      _message = 'Esa no es. ¡Intenta otra vez!';
      _messageGood = false;
    }
    refresh();
  }

  // --- Pista y reinicio ----------------------------------------------------------

  /// Resalta la primera letra de una palabra que aún no se ha encontrado.
  void hint() {
    if (_result != null) return;
    final pending = _placements.where((p) => !_found.contains(p.word)).toList();
    if (pending.isEmpty) return;

    final p = pending[_random.nextInt(pending.length)];
    _hintCell = p.cells.first;
    _message = 'Pista: empieza con «${p.word[0]}» y tiene ${p.word.length} letras';
    _messageGood = true;
    refresh();

    schedule(const Duration(seconds: 4), () {
      _hintCell = null;
      refresh();
    });
  }

  void restart() {
    cancelScheduled();
    _newGame();
    if (_useTimer) _startTimer();
    refresh();
  }

  // --- Interno ---------------------------------------------------------------

  void _markFound(String word, List<int> cells) {
    _found.add(word);
    final colorIndex = _found.length - 1;
    for (final c in cells) {
      _cellColor[c] = colorIndex;
    }
    _message = '¡Encontraste $word!';
    _messageGood = true;
    if (_found.length == _placements.length) _finish();
  }

  void _finish() {
    _ticker?.cancel();
    final s = _seconds;
    final stars = s <= 120
        ? 5
        : s <= 240
            ? 4
            : s <= 360
                ? 3
                : s <= 600
                    ? 2
                    : 1;

    _result = GameResult(
      title: '¡LO LOGRASTE!',
      scoreText: timeText,
      message: '¡Encontraste las ${_placements.length} palabras!',
      stars: stars,
      perfect: stars == 5,
    );
  }

  void _startTimer() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_result != null) return;
      _seconds++;
      refresh();
    });
  }

  void _newGame() {
    final n = model.size;
    final grid = List<String>.filled(n * n, '');
    final placements = <WordPlacement>[];

    final words = [for (final w in model.words) w.toUpperCase()]
      ..shuffle(_random);
    for (final word in words) {
      final cells = _placeWord(grid, word);
      if (cells != null) placements.add(WordPlacement(word, cells));
    }

    // Se rellena el resto con letras al azar.
    final letters = model.alphabet.split('');
    for (var i = 0; i < grid.length; i++) {
      if (grid[i].isEmpty) grid[i] = letters[_random.nextInt(letters.length)];
    }

    _grid = grid;
    _placements = placements;
    _found.clear();
    _cellColor.clear();
    _selection = [];
    _anchor = null;
    _hintCell = null;
    _message = null;
    _messageGood = false;
    _result = null;
    _seconds = 0;
  }

  /// Coloca la palabra en una posición al azar (se permite cruzar otra palabra
  /// solo si comparten la misma letra). Devuelve sus celdas.
  List<int>? _placeWord(List<String> grid, String word) {
    final n = model.size;
    final letters = word.split('');
    final len = letters.length;

    List<int>? tryAt(int r, int c, List<int> d) {
      final cells = <int>[];
      for (var i = 0; i < len; i++) {
        final rr = r + d[0] * i;
        final cc = c + d[1] * i;
        if (rr >= n || cc >= n) return null;
        final idx = rr * n + cc;
        if (grid[idx].isNotEmpty && grid[idx] != letters[i]) return null;
        cells.add(idx);
      }
      return cells;
    }

    List<int> write(List<int> cells) {
      for (var i = 0; i < len; i++) {
        grid[cells[i]] = letters[i];
      }
      return cells;
    }

    for (var attempt = 0; attempt < 300; attempt++) {
      final d = _dirs[_random.nextInt(_dirs.length)];
      final cells = tryAt(_random.nextInt(n), _random.nextInt(n), d);
      if (cells != null) return write(cells);
    }

    // Respaldo: recorre todo el tablero en orden.
    for (final d in _dirs) {
      for (var r = 0; r < n; r++) {
        for (var c = 0; c < n; c++) {
          final cells = tryAt(r, c, d);
          if (cells != null) return write(cells);
        }
      }
    }
    return null;
  }

  bool _sameLine(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}