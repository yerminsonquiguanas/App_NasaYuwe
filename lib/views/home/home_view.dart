import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/home_controller.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/navigation/app_route_observer.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with SingleTickerProviderStateMixin, RouteAware {
  late final HomeController _controller;
  late final AnimationController _anim;
  late final Animation<double> _entrada;

  @override
  void initState() {
    super.initState();
    _controller = context.read<HomeController>();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    // Un pequeño retardo inicial (15 %) deja terminar la transición de
    // pantalla antes de que el título empiece a moverse.
    _entrada = _anim.drive(
      CurveTween(
        curve: const Interval(0.15, 1.0, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ruta = ModalRoute.of(context);
    // Al suscribirse se llama a didPush() de inmediato (primera entrada).
    if (ruta != null) routeObserver.subscribe(this, ruta);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _controller.detenerBienvenida();
    _anim.dispose();
    super.dispose();
  }

  // --- RouteAware ---------------------------------------------------------

  /// El Home se muestra por primera vez.
  @override
  void didPush() => _entrar();

  /// Se vuelve al Home desde otra pantalla (info, chatbot, actividades).
  @override
  void didPopNext() => _entrar();

  /// Se sale hacia otra pantalla: se corta el sonido si seguía sonando.
  @override
  void didPushNext() => _controller.detenerBienvenida();

  void _entrar() {
    _anim.forward(from: 0);
    _controller.reproducirBienvenida();
  }

  // ------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final model = controller.model;

    return Scaffold(
      backgroundColor: AppColors.backgroundHome,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo a pantalla completa.
          Image.asset(
            AppAssets.backgroundHome,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: AppColors.backgroundHome),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final h = c.maxHeight;

                final botonSize = (h * 0.24).clamp(56.0, 120.0);
                final espacio = (h * 0.06).clamp(10.0, 28.0);
                final margen = (w * 0.04).clamp(12.0, 48.0);
                final personajesAlto = h * 0.62;
                final tituloSize = (h * 0.11).clamp(24.0, 64.0);

                return Stack(
                  // Permite que el título entre desde fuera del área segura.
                  clipBehavior: Clip.none,
                  children: [
                    // Personajes, centrados y un poco hacia arriba.
                    Align(
                      alignment: const Alignment(0, -0.35),
                      child: SizedBox(
                        height: personajesAlto,
                        width: w * 0.5,
                        child: Image.asset(
                          AppAssets.home,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.people,
                            color: Colors.white54,
                            size: 96,
                          ),
                        ),
                      ),
                    ),

                    // Botones izquierda: información e IA.
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: margen),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _BotonImagen(
                              asset: AppAssets.iconInfo,
                              etiqueta: model.etiquetaInfo,
                              size: botonSize,
                              iconoRespaldo: Icons.info,
                              colorRespaldo: const Color(0xFF4A6FC1),
                              onTap: () => controller.abrirInfo(context),
                            ),
                            SizedBox(height: espacio),
                            _BotonImagen(
                              asset: AppAssets.iconIa,
                              etiqueta: model.etiquetaChatbot,
                              size: botonSize,
                              iconoRespaldo: Icons.smart_toy,
                              colorRespaldo: const Color(0xFF5B2BA8),
                              onTap: () => controller.abrirChatbot(context),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Botón derecha: play (actividades).
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: EdgeInsets.only(right: margen),
                        child: _BotonImagen(
                          asset: AppAssets.iconPlay,
                          etiqueta: model.etiquetaActividades,
                          size: botonSize * 1.1,
                          iconoRespaldo: Icons.play_arrow_rounded,
                          colorRespaldo: const Color(0xFF7CC242),
                          onTap: () => controller.abrirActividades(context),
                        ),
                      ),
                    ),

                    // Título: entra de derecha a izquierda.
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: h * 0.03),
                        child: _TituloAnimado(
                          animacion: _entrada,
                          distancia: w,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              model.titulo,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: tituloSize,
                                fontWeight: FontWeight.w800,
                                color: const Color.fromARGB(255, 255, 191, 14),
                                shadows: const [
                                  Shadow(
                                    color: Color.fromARGB(255, 0, 0, 0),
                                    blurRadius: 6,
                                    offset: Offset(1, 2),
                                  ),
                                ],
                              ),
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
        ],
      ),
    );
  }
}

/// Desliza su contenido desde la derecha hasta su posición final,
/// con un fundido de entrada. [distancia] es el ancho disponible, así
/// siempre arranca completamente fuera de la pantalla.
class _TituloAnimado extends StatelessWidget {
  const _TituloAnimado({
    required this.animacion,
    required this.distancia,
    required this.child,
  });

  final Animation<double> animacion;
  final double distancia;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animacion,
      child: child,
      builder: (context, child) {
        final t = animacion.value;
        return Opacity(
          opacity: (t * 2).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(distancia * (1 - t), 0),
            child: child,
          ),
        );
      },
    );
  }
}

/// Botón circular hecho con una imagen, con tooltip y semántica
/// para lectores de pantalla.
class _BotonImagen extends StatelessWidget {
  const _BotonImagen({
    required this.asset,
    required this.etiqueta,
    required this.size,
    required this.onTap,
    required this.iconoRespaldo,
    required this.colorRespaldo,
  });

  final String asset;
  final String etiqueta;
  final double size;
  final VoidCallback onTap;
  final IconData iconoRespaldo;
  final Color colorRespaldo;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: etiqueta,
      child: Tooltip(
        message: etiqueta,
        child: GestureDetector(
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Image.asset(
              asset,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => DecoratedBox(
                decoration: BoxDecoration(
                  color: colorRespaldo,
                  shape: BoxShape.circle,
                ),
                child:
                    Icon(iconoRespaldo, color: Colors.white, size: size * 0.6),
              ),
            ),
          ),
        ),
      ),
    );
  }
}