import 'package:flutter/material.dart';
import '../models/drawing_model.dart';
import '../core/navigation/app_navigation.dart';

class DrawnLine {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final bool isEraser;

  DrawnLine({
    required this.points,
    required this.color,
    required this.strokeWidth,
    this.isEraser = false,
  });
}

class DrawingController extends ChangeNotifier {
  DrawingController({DrawingModel? model})
      : model = model ?? DrawingModel.predeterminado;

  final DrawingModel model;

  final GlobalKey canvasKey = GlobalKey();

  final List<DrawnLine> _lines = [];
  DrawnLine? _currentLine;

  Color _selectedColor = const Color(0xFFE53935);
  double _strokeWidth = 8.0;
  bool _isEraser = false;
  bool _isFillMode = false;
  Color _canvasColor = Colors.white;

  List<DrawnLine> get lines => _lines;
  DrawnLine? get currentLine => _currentLine;
  Color get selectedColor => _selectedColor;
  double get strokeWidth => _strokeWidth;
  bool get isEraser => _isEraser;
  bool get isFillMode => _isFillMode;
  Color get canvasColor => _canvasColor;

  void setColor(Color color) {
    _selectedColor = color;
    _isEraser = false;
    _isFillMode = false;
    notifyListeners();
  }

  void toggleEraser() {
    _isEraser = !_isEraser;
    _isFillMode = false;
    notifyListeners();
  }

  void toggleFillMode() {
    _isFillMode = !_isFillMode;
    _isEraser = false;
    notifyListeners();
  }

  void setStrokeWidth(double width) {
    _strokeWidth = width;
    notifyListeners();
  }

  void startLine(Offset point) {
    if (_isFillMode) {
      _canvasColor = _selectedColor;
      _isFillMode = false;
      notifyListeners();
      return;
    }

    _currentLine = DrawnLine(
      points: [point],
      color: _selectedColor,
      strokeWidth: _strokeWidth,
      isEraser: _isEraser,
    );

    notifyListeners();
  }

  void addPoint(Offset point) {
    if (_currentLine != null) {
      _currentLine!.points.add(point);
      notifyListeners();
    }
  }

  void endLine() {
    if (_currentLine != null) {
      _lines.add(_currentLine!);
      _currentLine = null;
      notifyListeners();
    }
  }

  void newPage() {
    _lines.clear();
    _currentLine = null;
    _canvasColor = Colors.white;
    _isEraser = false;
    _isFillMode = false;
    _selectedColor = const Color(0xFFE53935);
    _strokeWidth = 8.0;
    notifyListeners();
  }

  void back(BuildContext context) =>
      AppNavigation.volver(context);

  void goHome(BuildContext context) =>
      AppNavigation.irAlHome(context);

  Future<void> closeApp() =>
      AppNavigation.cerrarAplicacion();
}