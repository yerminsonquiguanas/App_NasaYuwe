import 'package:flutter/material.dart';

/// Da respuesta táctil: el hijo se encoge un poco mientras se presiona.
class Presionable extends StatefulWidget {
  const Presionable({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<Presionable> createState() => _PresionableState();
}

class _PresionableState extends State<Presionable> {
  bool _abajo = false;

  void _set(bool v) => setState(() => _abajo = v);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _abajo ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: widget.child,
      ),
    );
  }
}

/// Botón cuadrado redondeado, estilo "botón de juguete".
class BotonCuadrado extends StatelessWidget {
  const BotonCuadrado({
    super.key,
    required this.icono,
    required this.color,
    required this.etiqueta,
    required this.size,
    required this.onTap,
  });

  final IconData icono;
  final Color color;
  final String etiqueta;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final claro = Color.lerp(color, Colors.white, 0.3)!;
    final oscuro = Color.lerp(color, Colors.black, 0.35)!;

    return Semantics(
      button: true,
      label: etiqueta,
      excludeSemantics: true,
      child: Tooltip(
        message: etiqueta,
        child: Presionable(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [claro, color],
              ),
              borderRadius: BorderRadius.circular(size * 0.3),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(color: oscuro, offset: const Offset(0, 4)),
                const BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Icon(icono, color: Colors.white, size: size * 0.6),
          ),
        ),
      ),
    );
  }
}

/// Entrada escalonada: el hijo crece con un pequeño rebote y aparece.
/// [inicio] va de 0 a 1 e indica en qué momento de [animacion] arranca.
class Aparece extends StatelessWidget {
  const Aparece({
    super.key,
    required this.animacion,
    required this.inicio,
    required this.child,
  });

  final Animation<double> animacion;
  final double inicio;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fin = (inicio + 0.4).clamp(0.0, 1.0);
    final escala = animacion.drive(
      CurveTween(curve: Interval(inicio, fin, curve: Curves.easeOutBack)),
    );
    final opacidad = animacion.drive(
      CurveTween(curve: Interval(inicio, fin, curve: Curves.easeOut)),
    );

    return FadeTransition(
      opacity: opacidad,
      child: ScaleTransition(scale: escala, child: child),
    );
  }
}