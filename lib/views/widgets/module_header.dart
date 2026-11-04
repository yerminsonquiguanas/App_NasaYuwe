import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/text_common_model.dart';
import 'widgets_toys.dart';

const _amarilloVolver = Color(0xFFFFB300);
const _verdeInicio = Color(0xFF35C84B);
const _rojoCerrar = Color(0xFFFF3B3B);
const _textoOscuro = Color(0xFF2B3A3B);

/// Pregunta amablemente si de verdad quiere salir. Devuelve true si confirma.
Future<bool> mostrarDialogoSalir(BuildContext context, TextCommon t) async {
  final salir = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFFFFFBF0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        t.tituloSalir,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: AppColors.tituloMarron,
        ),
      ),
      content: Text(
        t.mensajeSalir,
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
            t.botonQuedarme,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            t.botonSalir,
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
  return salir ?? false;
}

/// Encabezado de las pantallas de módulo:
/// volver y casa a la izquierda, título al centro y cerrar a la derecha.
class EncabezadoModulo extends StatelessWidget {
  const EncabezadoModulo({
    super.key,
    required this.titulo,
    required this.textos,
    required this.tamanoBoton,
    required this.tamanoTitulo,
    required this.onVolver,
    required this.onInicio,
    required this.onCerrar,
  });

  final String titulo;
  final TextCommon textos;
  final double tamanoBoton;
  final double tamanoTitulo;
  final VoidCallback onVolver;
  final VoidCallback onInicio;

  /// Se ejecuta solo si el usuario confirma en el diálogo.
  final Future<void> Function() onCerrar;

  Future<void> _cerrar(BuildContext context) async {
    final salir = await mostrarDialogoSalir(context, textos);
    if (salir) await onCerrar();
  }

  @override
  Widget build(BuildContext context) {
    final espacio = tamanoBoton * 0.2;
    // Ambos lados miden lo mismo, así el título queda centrado de verdad.
    final lado = tamanoBoton * 2 + espacio;

    return Row(
      children: [
        SizedBox(
          width: lado,
          child: Row(
            children: [
              BotonCuadrado(
                icono: Icons.arrow_back_rounded,
                color: _amarilloVolver,
                etiqueta: textos.etiquetaVolver,
                size: tamanoBoton,
                onTap: onVolver,
              ),
              SizedBox(width: espacio),
              BotonCuadrado(
                icono: Icons.home_rounded,
                color: _verdeInicio,
                etiqueta: textos.etiquetaInicio,
                size: tamanoBoton,
                onTap: onInicio,
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: TituloColorido(texto: titulo, tamano: tamanoTitulo),
            ),
          ),
        ),
        SizedBox(
          width: lado,
          child: Align(
            alignment: Alignment.centerRight,
            child: BotonCuadrado(
              icono: Icons.close_rounded,
              color: _rojoCerrar,
              etiqueta: textos.etiquetaCerrar,
              size: tamanoBoton,
              onTap: () => _cerrar(context),
            ),
          ),
        ),
      ],
    );
  }
}

/// Título con cada letra de un color, con contorno para leerse sobre fondo oscuro.
class TituloColorido extends StatelessWidget {
  const TituloColorido({super.key, required this.texto, required this.tamano});

  final String texto;
  final double tamano;

  static const _colores = [
    Color(0xFFFF8A00),
    Color(0xFFFFC21A),
    Color(0xFF7ED321),
    Color(0xFF3AA0FF),
    Color(0xFFC95BD0),
    Color(0xFFFF4FA3),
  ];

  @override
  Widget build(BuildContext context) {
    final letras = <TextSpan>[];
    var i = 0;
    for (final rune in texto.runes) {
      final c = String.fromCharCode(rune);
      letras.add(
        TextSpan(
          text: c,
          style: c.trim().isEmpty
              ? null
              : TextStyle(color: _colores[i++ % _colores.length]),
        ),
      );
    }

    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: tamano,
          fontWeight: FontWeight.w900,
          shadows: const [
            Shadow(color: Colors.black54, offset: Offset(-1.2, -1.2)),
            Shadow(color: Colors.black54, offset: Offset(1.2, -1.2)),
            Shadow(color: Colors.black54, offset: Offset(-1.2, 1.2)),
            Shadow(color: Colors.black54, offset: Offset(1.2, 1.2)),
            Shadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        children: letras,
      ),
      maxLines: 1,
      textAlign: TextAlign.center,
    );
  }
}