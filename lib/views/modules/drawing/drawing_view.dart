// ignore: unused_import
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:provider/provider.dart';

import '../../../controllers/drawing_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../models/drawing_model.dart';
import '../../widgets/module_header.dart' show mostrarDialogoSalir;
import '../../widgets/widgets_toys.dart';

// ---------------------------------------------------------------------------
// COLORES DEL DISEÑO
// ---------------------------------------------------------------------------

const _pink = Color(0xFFFF6B81);
const _blue = Color(0xFF4D96FF);
const _green = Color(0xFF55C98A);
const _yellow = Color(0xFFFFD166);
const _orange = Color(0xFFFFA94D);
// ignore: unused_element
const _purple = Color(0xFF9B72CF);
const _darkText = Color(0xFF58351E);
const _canvasBorder = Color(0xFFFFC857);

// ---------------------------------------------------------------------------
// DRAWING VIEW
// ---------------------------------------------------------------------------

class DrawingView extends StatelessWidget {
  const DrawingView({super.key});

  Future<void> _confirmExit(
    DrawingController c,
    BuildContext context,
  ) async {
    final exit = await mostrarDialogoSalir(context, c.model.common);
    if (exit) await c.closeApp();
  }

  Future<void> _saveImage(
    DrawingController c,
    BuildContext context,
  ) async {
    try {
      final renderObject =
          c.canvasKey.currentContext?.findRenderObject();

      if (renderObject is! RenderRepaintBoundary) {
        throw Exception('No se encontró el lienzo.');
      }

      final image = await renderObject.toImage(pixelRatio: 3.0);

      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        throw Exception('No se pudo generar la imagen.');
      }

      final pngBytes = byteData.buffer.asUint8List();

      final result = await ImageGallerySaverPlus.saveImage(
        pngBytes,
        quality: 100,
        name: 'Dibujo_Nasa_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (result['isSuccess'] == true) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Dibujo guardado en la galería!'),
            backgroundColor: _green,
          ),
        );
      } else {
        throw Exception('No se pudo guardar.');
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: _pink,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DrawingController>();
    final model = c.model;

    return Scaffold(
      backgroundColor: const Color(0xFF243B55),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundNumbers,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(color: const Color(0xFF243B55)),
          ),

          Container(
            color: Colors.black.withValues(alpha: 0.30),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final h = box.maxHeight;
                final w = box.maxWidth;

                final margin = (w * 0.015).clamp(6.0, 18.0);
                final button = (h * 0.11).clamp(40.0, 54.0);
                final titleSize = (h * 0.055).clamp(20.0, 34.0);

                return Padding(
                  padding: EdgeInsets.all(margin),
                  child: Column(
                    children: [
                      _Header(
                        model: model,
                        button: button,
                        titleSize: titleSize,
                        onBack: () => c.back(context),
                        onHome: () => c.goHome(context),
                        onClose: () => _confirmExit(c, context),
                      ),

                      SizedBox(
                        height: (h * 0.015).clamp(4.0, 10.0),
                      ),

                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _GlassToolBar(
                              c: c,
                              onSave: () => _saveImage(c, context),
                            ),

                            SizedBox(
                              width: (w * 0.015).clamp(6.0, 12.0),
                            ),

                            Expanded(
                              child: _DrawingCanvas(c: c),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ENCABEZADO
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({
    required this.model,
    required this.button,
    required this.titleSize,
    required this.onBack,
    required this.onHome,
    required this.onClose,
  });

  final DrawingModel model;
  final double button;
  final double titleSize;
  final VoidCallback onBack;
  final VoidCallback onHome;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final gap = button * 0.15;
    final side = button * 2 + gap;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: side,
          child: Row(
            children: [
              _NavButton(
                icon: Icons.arrow_back_rounded,
                label: model.backLabel,
                size: button,
                color: _pink,
                onTap: onBack,
              ),
              SizedBox(width: gap),
              _NavButton(
                icon: Icons.home_rounded,
                label: model.homeLabel,
                size: button,
                color: _blue,
                onTap: onHome,
              ),
            ],
          ),
        ),

        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _TitleBadge(
                text: model.title,
                fontSize: titleSize,
              ),
            ),
          ),
        ),

        SizedBox(
          width: side,
          child: Align(
            alignment: Alignment.centerRight,
            child: _NavButton(
              icon: Icons.close_rounded,
              label: model.closeLabel,
              size: button,
              color: _green,
              onTap: onClose,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// BOTONES DE NAVEGACIÓN
// ---------------------------------------------------------------------------

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.size,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final double size;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Presionable(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(color, Colors.white, 0.25)!,
                color,
              ],
            ),
            borderRadius: BorderRadius.circular(size * 0.30),
            border: Border.all(
              color: Colors.white,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
              const BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: size * 0.58,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TÍTULO INFANTIL
// ---------------------------------------------------------------------------

class _TitleBadge extends StatelessWidget {
  const _TitleBadge({
    required this.text,
    required this.fontSize,
  });

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 1.2,
        vertical: fontSize * 0.35,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_yellow, _orange],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: _orange.withValues(alpha: 0.5),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
          const BoxShadow(
            color: Colors.black26,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: _darkText,
          letterSpacing: 1,
          shadows: const [
            Shadow(
              color: Colors.white70,
              offset: Offset(1, 1),
              blurRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// BARRA DE HERRAMIENTAS
// ---------------------------------------------------------------------------

class _GlassToolBar extends StatelessWidget {
  const _GlassToolBar({
    required this.c,
    required this.onSave,
  });

  final DrawingController c;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF344F6B),
            Color(0xFF1D3046),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white70,
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ActionButton(
                icon: Icons.note_add_rounded,
                color: _green,
                tooltip: c.model.newPageLabel,
                onTap: c.newPage,
              ),
              const SizedBox(width: 4),
              _ActionButton(
                icon: Icons.download_rounded,
                color: _blue,
                tooltip: c.model.saveLabel,
                onTap: onSave,
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8, horizontal: 5),
            child: Divider(
              color: Colors.white30,
              height: 1,
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 6,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final color in c.model.palette)
                    _ColorCircle(
                      color: color,
                      selected: c.selectedColor == color &&
                          !c.isEraser &&
                          !c.isFillMode,
                      onTap: () => c.setColor(color),
                    ),
                ],
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8, horizontal: 5),
            child: Divider(
              color: Colors.white30,
              height: 1,
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ToolButton(
                icon: Icons.auto_fix_normal_rounded,
                isSelected: c.isEraser,
                tooltip: c.model.eraserLabel,
                onTap: c.toggleEraser,
              ),
              const SizedBox(width: 4),
              _ToolButton(
                icon: Icons.format_color_fill_rounded,
                isSelected: c.isFillMode,
                tooltip: c.model.fillLabel,
                onTap: c.toggleFillMode,
              ),
            ],
          ),

          const SizedBox(height: 8),

          _ToolButton(
            icon: Icons.brush_rounded,
            color: c.selectedColor,
            isSelected: false,
            tooltip: 'Grosor',
            onTap: () {
              final newWidth = c.strokeWidth == 8.0
                  ? 16.0
                  : (c.strokeWidth == 16.0 ? 4.0 : 8.0);

              c.setStrokeWidth(newWidth);
            },
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------// BOTÓN DE ACCIÓN
// ---------------------------------------------------------------------------

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Presionable(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: Colors.white,
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 21,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CÍRCULOS DE COLOR
// ---------------------------------------------------------------------------

class _ColorCircle extends StatelessWidget {
  const _ColorCircle({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      child: Container(
        width: 29,
        height: 29,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Colors.white : Colors.white24,
            width: selected ? 3 : 1,
          ),
          boxShadow: [
            if (selected)
              BoxShadow(
                color: color.withValues(alpha: 0.7),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            const BoxShadow(
              color: Colors.black38,
              blurRadius: 3,
              offset: Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------// BOTONES DE HERRAMIENTAS
// ---------------------------------------------------------------------------

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isSelected = false,
    this.color = Colors.white,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isSelected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Presionable(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 36,
          decoration: BoxDecoration(
            color: isSelected
                ? _yellow
                : Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: isSelected ? Colors.white : Colors.white38,
              width: 2,
            ),
          ),
          child: Icon(
            icon,
            color: isSelected ? _darkText : color,
            size: 21,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------// LIENZO
// ---------------------------------------------------------------------------

class _DrawingCanvas extends StatelessWidget {
  const _DrawingCanvas({
    required this.c,
  });

  final DrawingController c;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _canvasBorder,
          width: 5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: RepaintBoundary(
        key: c.canvasKey,
        child: Container(
          color: c.canvasColor,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (details) =>
                c.startLine(details.localPosition),
            onPanUpdate: (details) =>
                c.addPoint(details.localPosition),
            onPanEnd: (_) => c.endLine(),
            child: CustomPaint(
              painter: _DrawingPainter(
                lines: c.lines,
                currentLine: c.currentLine,
                canvasColor: c.canvasColor,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PINTOR
// ---------------------------------------------------------------------------

class _DrawingPainter extends CustomPainter {
  final List<DrawnLine> lines;
  final DrawnLine? currentLine;
  final Color canvasColor;

  _DrawingPainter({
    required this.lines,
    this.currentLine,
    required this.canvasColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = canvasColor,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void drawLine(DrawnLine line) {
      if (line.points.isEmpty) return;

      paint.color = line.isEraser ? canvasColor : line.color;
      paint.strokeWidth = line.isEraser
          ? line.strokeWidth * 1.5
          : line.strokeWidth;

      if (line.points.length == 1) {
        canvas.drawCircle(
          line.points.first,
          paint.strokeWidth / 2,
          Paint()
            ..color = paint.color
            ..style = PaintingStyle.fill,
        );
        return;
      }

      final path = Path()
        ..moveTo(
          line.points.first.dx,
          line.points.first.dy,
        );

      for (var i = 1; i < line.points.length; i++) {
        path.lineTo(
          line.points[i].dx,
          line.points[i].dy,
        );
      }

      canvas.drawPath(path, paint);
    }

    for (final line in lines) {
      drawLine(line);
    }

    if (currentLine != null) {
      drawLine(currentLine!);
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) {
    return true;
  }
}