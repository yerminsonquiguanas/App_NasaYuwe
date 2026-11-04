// lib/views/start/start_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/start_controller.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../models/start_model.dart';

class StartView extends StatelessWidget {
  const StartView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<StartController>();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.fondoArriba,
              AppColors.fondoMedio,
              AppColors.fondoAbajo,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final logoSize = (c.maxHeight * 0.55).clamp(120.0, 260.0);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Center(child: _LogoPiya(size: logoSize)),
                    ),
                    Expanded(
                      flex: 6,
                      child: Center(
                        child: SingleChildScrollView(
                          child: _Textos(
                            model: controller.model,
                            onIniciar: () => controller.iniciar(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LogoPiya extends StatelessWidget {
  const _LogoPiya({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 1.1, // el logo es una elipse ligeramente alta
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.logoFondo,
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        AppAssets.logoPiya,
        fit: BoxFit.cover,
        // Respaldo mientras no exista la imagen en assets.
        errorBuilder: (_, __, ___) => Center(
          child: Text(
            'PIYA',
            style: TextStyle(
              fontSize: size * 0.3,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _Textos extends StatelessWidget {
  const _Textos({required this.model, required this.onIniciar});

  final StartModel model;
  final VoidCallback onIniciar;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          model.titulo,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
            color: AppColors.tituloMarron,
            shadows: [
              Shadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(1, 2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          model.subtitulo,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textoTeal,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          model.lema,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontStyle: FontStyle.italic,
            color: AppColors.textoTeal,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: onIniciar,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.botonVerde,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            elevation: 4,
          ),
          child: Text(
            model.textoBoton,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
      ],
    );
  }
}