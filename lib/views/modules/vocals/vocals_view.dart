import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/vocals_controller.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/vocals_model.dart';
import '../../widgets/module_header.dart';
import '../../widgets/widgets_toys.dart';

/// Proporción ancho/alto de los botones. Las imágenes deben exportarse así
/// (p. ej. 816 × 240 px) para que no se deformen.
const _proporcion = 3.4;
const _altoMin = 64.0;
const _altoMax = 170.0;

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
    // Los botones aparecen uno tras otro al abrir la pantalla.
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
          // Fondo de fieltro (el mismo para todos los módulos).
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
/// manteniendo siempre la proporción de las imágenes.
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
        final columnas = c.maxWidth >= 560 ? 2 : 1;
        final filas = (categorias.length / columnas).ceil();
        final espacio = (c.maxWidth * 0.02).clamp(8.0, 20.0);

        // El tamaño lo limita lo que se acabe primero: alto o ancho.
        final anchoMax = (c.maxWidth - espacio * (columnas - 1)) / columnas;
        final altoPorFila = (c.maxHeight - espacio * (filas - 1)) / filas;

        var alto = altoPorFila < anchoMax / _proporcion
            ? altoPorFila
            : anchoMax / _proporcion;
        var cabe = true;
        if (alto < _altoMin) {
          // No caben todos con tamaño cómodo: se vuelve desplazable.
          cabe = false;
          alto = _altoMin < anchoMax / _proporcion
              ? _altoMin
              : anchoMax / _proporcion;
        }
        if (alto > _altoMax) alto = _altoMax;
        final ancho = alto * _proporcion;

        final paso = 0.5 / categorias.length;

        final contenido = <Widget>[];
        for (var f = 0; f < filas; f++) {
          final fila = <Widget>[];
          for (var k = 0; k < columnas; k++) {
            final i = f * columnas + k;
            if (k > 0) fila.add(SizedBox(width: espacio));
            fila.add(
              SizedBox(
                width: ancho,
                height: alto,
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
                // Se decodifica al tamaño real en pantalla: ahorra memoria.
                Image.asset(
                  categoria.imagen,
                  fit: BoxFit.fill,
                  cacheWidth: (ancho * dpr).round(),
                  errorBuilder: (_, __, ___) => _FondoRespaldo(
                    color: categoria.colorRespaldo,
                    alto: alto,
                  ),
                ),
                // El texto va por código: nítido, editable y accesible.
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ancho * 0.2,
                    vertical: alto * 0.1,
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: ancho * 0.6,
                        child: Text(
                          categoria.nombre.toUpperCase(),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: (alto * 0.2).clamp(11.0, 24.0),
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                            letterSpacing: 0.4,
                            color: categoria.colorTexto,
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

/// Aspecto del botón mientras no exista su imagen.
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
        borderRadius: BorderRadius.circular(alto * 0.45),
        border: Border.all(color: Color.lerp(color, Colors.black, 0.25)!, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 3)),
        ],
      ),
    );
  }
}