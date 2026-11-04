import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/activities_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/activity_model.dart';
import 'background_activities_view.dart';

const _textoOscuro = Color(0xFF2B3A3B);
const _verdeVolver = Color(0xFF35C84B);
const _rojoCerrar = Color(0xFFFF3B3B);

// Alto mínimo y máximo de cada tarjeta, y ancho máximo de la cuadrícula.
const _altoMin = 72.0;
const _altoMax = 170.0;
const _anchoMax = 1100.0;

class ActivitiesView extends StatefulWidget {
  const ActivitiesView({super.key});

  @override
  State<ActivitiesView> createState() => _ActivitiesViewState();
}

class _ActivitiesViewState extends State<ActivitiesView>
    with SingleTickerProviderStateMixin {
  late final ActivitiesController _controller;
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _controller = context.read<ActivitiesController>();
    // Las tarjetas aparecen una tras otra al abrir la pantalla.
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  /// Pregunta antes de cerrar, para evitar salidas accidentales.
  Future<void> _confirmarSalida() async {
    final model = _controller.model;

    final salir = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFFBF0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          model.tituloSalir,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.tituloMarron,
          ),
        ),
        content: Text(
          model.mensajeSalir,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: _textoOscuro),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsOverflowAlignment: OverflowBarAlignment.center,
        actionsOverflowButtonSpacing: 8,
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.botonVerde,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            ),
            child: Text(
              model.botonQuedarme,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              model.botonSalir,
              style: const TextStyle(
                color: _rojoCerrar,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );

    if (salir == true) await _controller.cerrarApp();
  }

  @override
  Widget build(BuildContext context) {
    final model = _controller.model;

    return Scaffold(
      backgroundColor: const Color(0xFF5CC3FF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const BackgroundActivities(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final h = c.maxHeight;
                final w = c.maxWidth;
                final boton = (h * 0.14).clamp(44.0, 60.0);
                final margen = (w * 0.025).clamp(10.0, 28.0);
                final tituloSize = (h * 0.075).clamp(20.0, 38.0);
                final anchoTitulo = (w * 0.42).clamp(220.0, 520.0);

                return Padding(
                  padding: EdgeInsets.all(margen),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _BotonCuadrado(
                            icono: Icons.home_rounded,
                            color: _verdeVolver,
                            etiqueta: model.etiquetaVolver,
                            size: boton,
                            onTap: () => _controller.volverAlHome(context),
                          ),
                          Expanded(
                            child: Center(
                              child: SizedBox(
                                width: anchoTitulo,
                                child: ArcoirisTitulo(
                                  texto: model.titulo,
                                  alto: boton * 1.15,
                                  tamanoTexto: tituloSize,
                                ),
                              ),
                            ),
                          ),
                          _BotonCuadrado(
                            icono: Icons.close_rounded,
                            color: _rojoCerrar,
                            etiqueta: model.etiquetaCerrar,
                            size: boton,
                            onTap: _confirmarSalida,
                          ),
                        ],
                      ),
                      SizedBox(height: margen * 0.8),
                      Expanded(
                        child: _Cuadricula(
                          actividades: _controller.actividades,
                          animacion: _anim,
                          onTap: (a) => _controller.abrir(context, a),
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

/// Da respuesta táctil: el hijo se encoge un poco mientras se presiona.
class _Presionable extends StatefulWidget {
  const _Presionable({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Presionable> createState() => _PresionableState();
}

class _PresionableState extends State<_Presionable> {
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
class _BotonCuadrado extends StatelessWidget {
  const _BotonCuadrado({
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
        child: _Presionable(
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

/// Cuadrícula que reparte todas las tarjetas en el espacio disponible.
/// Si no caben con un tamaño cómodo, se vuelve desplazable.
class _Cuadricula extends StatelessWidget {
  const _Cuadricula({
    required this.actividades,
    required this.animacion,
    required this.onTap,
  });

  final List<Activity> actividades;
  final Animation<double> animacion;
  final ValueChanged<Activity> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final horizontal = c.maxWidth >= c.maxHeight * 1.2;
        final columnas = horizontal ? 5 : (c.maxWidth >= 480 ? 4 : 3);
        final filas = (actividades.length / columnas).ceil();

        final ancho = c.maxWidth > _anchoMax ? _anchoMax : c.maxWidth;
        final espacio = (ancho * 0.018).clamp(8.0, 18.0);

        final anchoTarjeta = (ancho - espacio * (columnas - 1)) / columnas;
        final altoAjustado = (c.maxHeight - espacio * (filas - 1)) / filas;
        final cabe = altoAjustado >= _altoMin;
        final altoTarjeta = altoAjustado.clamp(_altoMin, _altoMax);

        final paso = 0.55 / actividades.length;

        return Center(
          child: SizedBox(
            width: ancho,
            child: GridView.count(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              crossAxisCount: columnas,
              mainAxisSpacing: espacio,
              crossAxisSpacing: espacio,
              childAspectRatio: anchoTarjeta / altoTarjeta,
              physics: cabe
                  ? const NeverScrollableScrollPhysics()
                  : const BouncingScrollPhysics(),
              children: [
                for (var i = 0; i < actividades.length; i++)
                  _Aparece(
                    animacion: animacion,
                    inicio: i * paso,
                    child: _TarjetaActividad(
                      actividad: actividades[i],
                      onTap: () => onTap(actividades[i]),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Entrada escalonada: la tarjeta crece con un pequeño rebote y aparece.
class _Aparece extends StatelessWidget {
  const _Aparece({
    required this.animacion,
    required this.inicio,
    required this.child,
  });

  final Animation<double> animacion;
  final double inicio;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fin = inicio + 0.4;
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

/// Contorno oscuro alrededor del texto, para que se lea sobre cualquier color.
List<Shadow> _contorno(Color c) => [
      Shadow(color: c, offset: const Offset(-1.2, -1.2)),
      Shadow(color: c, offset: const Offset(1.2, -1.2)),
      Shadow(color: c, offset: const Offset(-1.2, 1.2)),
      Shadow(color: c, offset: const Offset(1.2, 1.2)),
    ];

class _TarjetaActividad extends StatelessWidget {
  const _TarjetaActividad({required this.actividad, required this.onTap});

  final Activity actividad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = actividad;
    final claro = Color.lerp(a.color, Colors.white, 0.28)!;
    final etiqueta = Color.lerp(a.color, Colors.black, 0.18)!;
    final relieve = Color.lerp(a.color, Colors.black, 0.28)!;
    final contorno = Color.lerp(a.color, Colors.black, 0.6)!;

    return Semantics(
      button: true,
      label: a.nombre,
      excludeSemantics: true,
      child: _Presionable(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [claro, a.color],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              // Sombra sólida abajo: da efecto de botón con relieve.
              BoxShadow(color: relieve, offset: const Offset(0, 5)),
              const BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              final alto = box.maxHeight;
              final etiquetaAlto = (alto * 0.27).clamp(20.0, 36.0);

              return Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(8, alto * 0.06, 8, 2),
                      child: _Ilustracion(a),
                    ),
                  ),
                  Container(
                    height: etiquetaAlto,
                    margin: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: etiqueta,
                      borderRadius: BorderRadius.circular(etiquetaAlto / 2),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        a.nombre,
                        style: TextStyle(
                          fontSize: (etiquetaAlto * 0.55).clamp(11.0, 18.0),
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: _contorno(contorno),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Imagen propia si existe; si no, los emojis de la actividad.
class _Ilustracion extends StatelessWidget {
  const _Ilustracion(this.actividad);

  final Activity actividad;

  @override
  Widget build(BuildContext context) {
    final emojis = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(actividad.emojis, style: const TextStyle(fontSize: 64)),
    );

    final ruta = actividad.imagen;
    if (ruta == null) return emojis;

    return Image.asset(
      ruta,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => emojis,
    );
  }
}