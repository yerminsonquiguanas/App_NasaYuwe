import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/start_controller.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../models/start_model.dart';

// Opacidad de la tarjeta blanca que sostiene el logo y los textos
// (1.0 = totalmente blanca; más bajo deja ver más el paisaje).
const _opacidadTarjeta = 0.86;

const _navy = Color(0xFF1B2B5E);

class StartView extends StatefulWidget {
  const StartView({super.key});

  @override
  State<StartView> createState() => _StartViewState();
}

class _StartViewState extends State<StartView> with TickerProviderStateMixin {
  late AnimationController _entrada;
  late AnimationController _flotacion;

  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _cardScale;
  late Animation<Offset> _textoSlide;
  late Animation<double> _textoFade;
  late Animation<double> _botonScale;

  @override
  void initState() {
    super.initState();

    // Animación de entrada
    _entrada = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrada,
        curve: const Interval(0.0, 0.65, curve: Curves.elasticOut),
      ),
    );

    _logoFade = CurvedAnimation(
      parent: _entrada,
      curve: const Interval(0.0, 0.45, curve: Curves.easeIn),
    );

    // La tarjeta aparece con un pequeño rebote.
    _cardScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrada,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    _textoSlide = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entrada,
        curve: const Interval(0.25, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _textoFade = CurvedAnimation(
      parent: _entrada,
      curve: const Interval(0.25, 0.75, curve: Curves.easeIn),
    );

    _botonScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrada,
        curve: const Interval(0.60, 1.0, curve: Curves.elasticOut),
      ),
    );

    // Movimiento permanente: flota el logo, pulsa el botón y brillan los destellos.
    _flotacion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _entrada.forward();
  }

  @override
  void dispose() {
    _entrada.dispose();
    _flotacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<StartController>();
    final model = controller.model;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppAssets.backgroundEwa),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              // Los personajes del fondo están a la izquierda: en horizontal
              // la tarjeta va a la derecha; en vertical, abajo.
              final horizontal = c.maxWidth >= c.maxHeight * 1.15;
              final cardW = horizontal
                  ? (c.maxWidth * 0.46).clamp(300.0, 560.0).toDouble()
                  : (c.maxWidth - 32).clamp(260.0, 560.0).toDouble();

              return Stack(
                fit: StackFit.expand,
                children: [
                  // Destellos en el cielo.
                  Positioned(
                    top: 12,
                    right: 18,
                    child: _Brillo(
                      animacion: _flotacion,
                      size: 34,
                      color: const Color(0xFFFFD84D),
                    ),
                  ),
                  Positioned(
                    top: 22,
                    left: c.maxWidth * 0.52,
                    child: _Brillo(
                      animacion: _flotacion,
                      size: 22,
                      color: Colors.white,
                      fase: 0.35,
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: _Brillo(
                      animacion: _flotacion,
                      size: 28,
                      color: const Color(0xFFFF8FB8),
                      fase: 0.65,
                    ),
                  ),

                  Align(
                    alignment: horizontal
                        ? Alignment.centerRight
                        : Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        8,
                        horizontal ? 22 : 16,
                        8,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: cardW,
                          maxHeight: c.maxHeight - 16,
                        ),
                        child: FadeTransition(
                          opacity: _logoFade,
                          child: ScaleTransition(
                            scale: _cardScale,
                            child: _tarjeta(controller, model, cardW),
                          ),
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

  // TARJETA: logo + textos + botón. Si no cabe en alto, todo se encoge junto.
  Widget _tarjeta(StartController controller, StartModel model, double cardW) {
    final innerW = cardW - 40;
    // Factor de escala: todos los tamaños salen del ancho de la tarjeta.
    final u = (innerW / 380).clamp(0.6, 1.5).toDouble();
    final lineas = _partirTitulo(model.titulo);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: _opacidadTarjeta),
        borderRadius: BorderRadius.circular(38),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: innerW,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _logo(innerW * 0.66),
              SizedBox(height: 10 * u),

              SlideTransition(
                position: _textoSlide,
                child: FadeTransition(
                  opacity: _textoFade,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final linea in lineas)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _TituloLlamativo(texto: linea, size: 36 * u),
                        ),
                      SizedBox(height: 8 * u),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _Cinta(texto: model.subtitulo, size: 19 * u),
                      ),
                      SizedBox(height: 6 * u),
                      Text(
                        model.lema,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16 * u,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: const Color(0xFF0B5560),
                        ),
                      ),
                      SizedBox(height: 10 * u),
                    ],
                  ),
                ),
              ),

              // BOTÓN: entra con rebote y luego pulsa suavemente.
              ScaleTransition(
                scale: _botonScale,
                child: AnimatedBuilder(
                  animation: _flotacion,
                  builder: (context, child) => Transform.scale(
                    scale: 1.0 + 0.045 * _flotacion.value,
                    child: child,
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => controller.iniciar(context),
                    icon: Icon(Icons.play_arrow_rounded, size: 28 * u),
                    label: Text(
                      model.textoBoton,
                      style: TextStyle(
                        fontSize: 17 * u,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.botonVerde,
                      foregroundColor: Colors.white,
                      elevation: 8,
                      shadowColor: Colors.green.shade900,
                      shape: const StadiumBorder(
                        side: BorderSide(color: Colors.white, width: 3),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 26 * u,
                        vertical: 11 * u,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 8 * u),

              FadeTransition(
                opacity: _textoFade,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _Etiqueta(
                    texto: '✦  Nuestra lengua, nuestra identidad  ✦',
                    size: 12 * u,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Parte el título en dos líneas por el último espacio:
  /// "KWE'SX YUWE PIYAKA" → "KWE'SX YUWE" y "PIYAKA".
  static List<String> _partirTitulo(String t) {
    final i = t.lastIndexOf(' ');
    return i < 0 ? [t] : [t.substring(0, i), t.substring(i + 1)];
  }

  // LOGO EWA ANIMADO (placa con borde multicolor)
  Widget _logo(double ancho) {
    return AnimatedBuilder(
      animation: Listenable.merge([_entrada, _flotacion]),
      child: _Placa(ancho: ancho),
      builder: (context, child) {
        final movimiento = -5 + (_flotacion.value * 10);

        return Transform.translate(
          offset: Offset(0, movimiento),
          child: Opacity(
            opacity: _logoFade.value.clamp(0.0, 1.0).toDouble(),
            child: Transform.scale(scale: _logoScale.value, child: child),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Logo
// ---------------------------------------------------------------------------

/// Placa blanca con borde de los colores del logo.
class _Placa extends StatelessWidget {
  const _Placa({required this.ancho});

  final double ancho;

  @override
  Widget build(BuildContext context) {
    final alto = ancho / 2.4;

    return Container(
      width: ancho,
      height: alto,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(alto * 0.32),
        gradient: const SweepGradient(
          colors: [
            Color(0xFF12B5A8),
            Color(0xFFFFB400),
            Color(0xFFE5322D),
            Color(0xFF2F6FDD),
            Color(0xFF12B5A8),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: alto * 0.12,
          vertical: alto * 0.06,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(alto * 0.28),
        ),
        child: Image.asset(
          AppAssets.logoEwa,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              'EWA',
              style: TextStyle(
                fontSize: alto * 0.5,
                fontWeight: FontWeight.w900,
                color: _navy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Textos
// ---------------------------------------------------------------------------

/// Título estilo "sticker": cada letra de un color, con contorno azul marino
/// grueso y sombra, para que se lea sobre cualquier fondo.
class _TituloLlamativo extends StatelessWidget {
  const _TituloLlamativo({required this.texto, required this.size});

  final String texto;
  final double size;

  static const _colores = [
    Color(0xFFE5322D), // rojo
    Color(0xFFFFB400), // amarillo
    Color(0xFF12B5A8), // turquesa
    Color(0xFF2F6FDD), // azul
    Color(0xFFFF6FA5), // rosa
  ];

  @override
  Widget build(BuildContext context) {
    TextStyle base({Paint? contorno}) => TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          letterSpacing: size * 0.04,
          height: 1.0,
          foreground: contorno,
        );

    Paint trazo(Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.26
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    // Relleno: una letra de cada color (los espacios no cuentan).
    var i = 0;
    final relleno = Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          letterSpacing: size * 0.04,
          height: 1.0,
        ),
        children: [
          for (final ch in texto.split(''))
            TextSpan(
              text: ch,
              style: ch.trim().isEmpty
                  ? null
                  : TextStyle(color: _colores[i++ % _colores.length]),
            ),
        ],
      ),
      textAlign: TextAlign.center,
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        // Sombra suave debajo.
        Transform.translate(
          offset: Offset(0, size * 0.09),
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: base(contorno: trazo(Colors.black.withAlpha(70))),
          ),
        ),
        // Contorno azul marino.
        Text(
          texto,
          textAlign: TextAlign.center,
          style: base(contorno: trazo(_navy)),
        ),
        relleno,
      ],
    );
  }
}

/// Cinta turquesa para el subtítulo.
class _Cinta extends StatelessWidget {
  const _Cinta({required this.texto, required this.size});

  final String texto;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size * 0.9,
        vertical: size * 0.3,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF19C3B5), Color(0xFF0B8F94)],
        ),
        borderRadius: BorderRadius.circular(size * 1.2),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: const [
          BoxShadow(color: Color(0xFF065A5E), offset: Offset(0, 3)),
        ],
      ),
      child: Text(
        texto,
        maxLines: 1,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          shadows: const [
            Shadow(color: Color(0xFF065A5E), offset: Offset(-1, -1)),
            Shadow(color: Color(0xFF065A5E), offset: Offset(1, -1)),
            Shadow(color: Color(0xFF065A5E), offset: Offset(-1, 1)),
            Shadow(color: Color(0xFF065A5E), offset: Offset(1, 1)),
          ],
        ),
      ),
    );
  }
}

/// Píldora amarilla para la frase final.
class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.texto, required this.size});

  final String texto;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: size * 1.2, vertical: size * 0.35),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3C4),
        borderRadius: BorderRadius.circular(size * 1.5),
        border: Border.all(color: const Color(0xFFFFD166), width: 2),
      ),
      child: Text(
        texto,
        maxLines: 1,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF8A5A00),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Destellos del cielo
// ---------------------------------------------------------------------------

/// Estrella que brilla (crece y se encoge) y gira un poco.
class _Brillo extends StatelessWidget {
  const _Brillo({
    required this.animacion,
    required this.size,
    required this.color,
    this.fase = 0,
  });

  final Animation<double> animacion;
  final double size;
  final Color color;

  /// Desfase (0 a 1) para que los destellos no brillen todos a la vez.
  final double fase;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animacion,
      builder: (context, _) {
        final t = (animacion.value + fase) % 1.0;
        final escala = 0.8 + 0.4 * math.sin(t * math.pi);

        return Transform.rotate(
          angle: t * 0.6,
          child: Transform.scale(
            scale: escala,
            child: Icon(
              Icons.auto_awesome,
              size: size,
              color: color.withValues(alpha: 0.92),
            ),
          ),
        );
      },
    );
  }
}