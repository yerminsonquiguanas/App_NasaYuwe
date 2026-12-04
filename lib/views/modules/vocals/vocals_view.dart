import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/vocals_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/vocals_model.dart';
import '../../widgets/module_header.dart';
import '../../widgets/widgets_toys.dart';

// Mantenemos la proporción pero ya no limitará el tamaño de forma estricta
const _altoMin = 80.0; // Aumentamos el alto mínimo
// Aumentamos el alto máximo

class VocalesView extends StatefulWidget {
  const VocalesView({super.key});

  @override
  State<VocalesView> createState() => _VocalesViewState();
}

class _VocalesViewState extends State<VocalesView>
    with SingleTickerProviderStateMixin {
  late final VocalsController _controller;
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _controller = context.read<VocalsController>();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = _controller.model;

    return Scaffold(
      backgroundColor: AppColors.backgroundHome,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundFieltro,
            fit: BoxFit.cover,
            errorBuilder: (_, error, ___) {
              debugPrint('Error cargando imagen de fondo: $error');
              return const ColoredBox(color: AppColors.backgroundHome);
            }
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final h = c.maxHeight;
                final w = c.maxWidth;
                final boton = (h * 0.14).clamp(44.0, 60.0);
                final margen = (w * 0.025).clamp(10.0, 28.0);
                final tituloSize = (h * 0.09).clamp(24.0, 44.0);

                return Padding(
                  padding: EdgeInsets.all(margen),
                  child: Column(
                    children: [
                      EncabezadoModulo(
                        titulo: model.titulo,
                        textos: model.textos,
                        tamanoBoton: boton,
                        tamanoTitulo: tituloSize,
                        onVolver: () => _controller.volver(context),
                        onInicio: () => _controller.irAlInicio(context),
                        onCerrar: _controller.cerrarApp,
                      ),
                      SizedBox(height: margen * 0.6),
                      Expanded(
                        child: _Botonera(
                          categorias: model.categorias,
                          animacion: _anim,
                          onTap: (cat) =>
                              _controller.abrirCategoria(context, cat),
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

/// Reparte los botones en 2 columnas (o 1 si la pantalla es angosta)
/// haciendo que ocupen todo el espacio disponible (estirándolos).
class _Botonera extends StatelessWidget {
  const _Botonera({
    required this.categorias,
    required this.animacion,
    required this.onTap,
  });

  final List<CategoryVocal> categorias;
  final Animation<double> animacion;
  final ValueChanged<CategoryVocal> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final columnas = c.maxWidth >= 600 ? 2 : 1; // Ajustado a 600 para pantallas un poco más anchas
        final filas = (categorias.length / columnas).ceil();
        final espacio = (c.maxWidth * 0.025).clamp(10.0, 24.0);

        // Calculamos el ancho y alto exactos disponibles para cada celda
        final anchoCelda = (c.maxWidth - espacio * (columnas - 1)) / columnas;
        final altoCelda = (c.maxHeight - espacio * (filas - 1)) / filas;

        // Si el alto de la celda es muy pequeño, forzamos un scroll
        final cabe = altoCelda >= _altoMin;

        final paso = 0.5 / categorias.length;
        final contenido = <Widget>[];

        for (var f = 0; f < filas; f++) {
          final fila = <Widget>[];
          for (var k = 0; k < columnas; k++) {
            final i = f * columnas + k;
            if (k > 0) fila.add(SizedBox(width: espacio));
            
            // La tarjeta ocupa todo el ancho y alto de la celda calculada
            fila.add(
              SizedBox(
                width: anchoCelda,
                height: cabe ? altoCelda : _altoMin, // Si no cabe, usa el alto mínimo
                child: i < categorias.length
                    ? Aparece(
                        animacion: animacion,
                        inicio: i * paso,
                        child: _BotonFieltro(
                          categoria: categorias[i],
                          onTap: () => onTap(categorias[i]),
                        ),
                      )
                    : null,
              ),
            );
          }
          contenido.add(Row(mainAxisSize: MainAxisSize.min, children: fila));
          if (f < filas - 1) contenido.add(SizedBox(height: espacio));
        }

        return Center(
          child: SingleChildScrollView(
            physics: cabe
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(),
            child: Column(mainAxisSize: MainAxisSize.min, children: contenido),
          ),
        );
      },
    );
  }
}

class _BotonFieltro extends StatelessWidget {
  const _BotonFieltro({required this.categoria, required this.onTap});

  final CategoryVocal categoria;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: categoria.nombre,
      excludeSemantics: true,
      child: Presionable(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, box) {
            final ancho = box.maxWidth;
            final alto = box.maxHeight;
            final dpr = MediaQuery.devicePixelRatioOf(context);

            return Stack(
              fit: StackFit.expand,
              children: [
                // Imagen de fondo (se estira para llenar la tarjeta grande)
                Image.asset(
                  categoria.imagen,
                  fit: BoxFit.fill, // Usamos fill para que llene toda la tarjeta sin importar su forma
                  cacheWidth: (ancho * dpr).round(),
                  errorBuilder: (_, __, ___) => _FondoRespaldo(
                    color: categoria.colorRespaldo,
                    alto: alto,
                  ),
                ),
                // Texto sobre la imagen
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ancho * 0.15,
                    vertical: alto * 0.1,
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: ancho * 0.7,
                        child: Text(
                          categoria.nombre.toUpperCase(),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: TextStyle(
                            // El texto ahora escala dinámicamente con el alto de la tarjeta
                            fontSize: (alto * 0.28).clamp(14.0, 32.0),
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                            letterSpacing: 0.5,
                            color: categoria.colorTexto,
                            shadows: [
                              // Sombra sutil al texto para que resalte sobre la imagen
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(1, 1),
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
    );
  }
}

class _FondoRespaldo extends StatelessWidget {
  const _FondoRespaldo({required this.color, required this.alto});

  final Color color;
  final double alto;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(color, Colors.white, 0.25)!, color],
        ),
        borderRadius: BorderRadius.circular(alto * 0.3), // Borde más redondeado
        border: Border.all(color: Color.lerp(color, Colors.black, 0.25)!, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4)),
        ],
      ),
    );
  }
}