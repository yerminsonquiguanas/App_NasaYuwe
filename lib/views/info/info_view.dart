import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/info_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/info_model.dart';

const _textoCuerpo = Color(0xFF2B3A3B);
const _estiloCuerpo = TextStyle(fontSize: 15, height: 1.45, color: _textoCuerpo);

class InfoView extends StatelessWidget {
  const InfoView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<InfoController>();
    final model = controller.model;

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
              // Ancho suficiente: menú a la izquierda. Si no, arriba.
              final lateral = c.maxWidth >= 600;

              final menu = _Menu(
                actual: controller.seccionActual,
                lateral: lateral,
                onSeleccionar: controller.seleccionar,
              );

              final panel = Padding(
                padding: EdgeInsets.fromLTRB(lateral ? 8 : 16, 8, 16, 16),
                child: _Panel(seccion: controller.seccionActual, model: model),
              );

              return Column(
                children: [
                  _Encabezado(
                    titulo: model.titulo,
                    onVolver: () => controller.volver(context),
                  ),
                  Expanded(
                    child: lateral
                        ? Row(
                            children: [
                              SizedBox(width: 220, child: menu),
                              Expanded(child: panel),
                            ],
                          )
                        : Column(
                            children: [
                              menu,
                              Expanded(child: panel),
                            ],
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

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.titulo, required this.onVolver});

  final String titulo;
  final VoidCallback onVolver;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: onVolver,
            tooltip: 'Volver',
            iconSize: 28,
            color: AppColors.textoTeal,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              titulo,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.tituloMarron,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menú de secciones: columna (lateral) o fila desplazable (arriba).
class _Menu extends StatelessWidget {
  const _Menu({
    required this.actual,
    required this.lateral,
    required this.onSeleccionar,
  });

  final InfoSeccion actual;
  final bool lateral;
  final ValueChanged<InfoSeccion> onSeleccionar;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final s in InfoSeccion.values)
        _ItemMenu(
          seccion: s,
          activo: s == actual,
          onTap: () => onSeleccionar(s),
        ),
    ];

    if (lateral) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: items),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  const _ItemMenu({
    required this.seccion,
    required this.activo,
    required this.onTap,
  });

  final InfoSeccion seccion;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorTexto = activo ? Colors.white : AppColors.textoTeal;

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Semantics(
        button: true,
        selected: activo,
        child: Material(
          color: activo ? AppColors.botonVerde : const Color(0xCCFFFFFF),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(seccion.icono, size: 20, color: colorTexto),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      seccion.etiqueta,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: colorTexto,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta blanca con scroll que muestra la sección elegida.
class _Panel extends StatelessWidget {
  const _Panel({required this.seccion, required this.model});

  final InfoSeccion seccion;
  final InfoModel model;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xD9FFFFFF),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: KeyedSubtree(
            key: ValueKey(seccion),
            child: switch (seccion) {
              InfoSeccion.funcion => _SeccionFuncion(model: model),
              InfoSeccion.voces => _SeccionVoces(model: model),
              InfoSeccion.version => _SeccionVersion(model: model),
            },
          ),
        ),
      ),
    );
  }
}

class _SeccionFuncion extends StatelessWidget {
  const _SeccionFuncion({required this.model});
  final InfoModel model;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(model.proposito, style: _estiloCuerpo),
        const SizedBox(height: 8),
        Text(
          model.lema,
          style: const TextStyle(
            fontSize: 15,
            fontStyle: FontStyle.italic,
            height: 1.45,
            color: AppColors.textoTeal,
          ),
        ),
        const SizedBox(height: 18),
        for (final f in model.funciones)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _FilaIcono(
              icono: f.icono,
              titulo: f.titulo,
              descripcion: f.descripcion,
            ),
          ),
      ],
    );
  }
}

class _SeccionVoces extends StatelessWidget {
  const _SeccionVoces({required this.model});
  final InfoModel model;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(model.introVoces, style: _estiloCuerpo),
        const SizedBox(height: 18),
        for (final v in model.voces)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _FilaIcono(
              icono: Icons.mic_rounded,
              titulo: v.nombre,
              descripcion: v.rol,
            ),
          ),
      ],
    );
  }
}

class _SeccionVersion extends StatelessWidget {
  const _SeccionVersion({required this.model});
  final InfoModel model;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              model.version,
              style: const TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.w800,
                color: AppColors.tituloMarron,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                model.nombreVersion,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textoTeal,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Esta versión incluye:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textoTeal,
          ),
        ),
        const SizedBox(height: 10),
        for (final n in model.novedades)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: AppColors.botonVerde,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(n, style: _estiloCuerpo)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Fila reutilizable: círculo con icono + título + descripción.
class _FilaIcono extends StatelessWidget {
  const _FilaIcono({
    required this.icono,
    required this.titulo,
    required this.descripcion,
  });

  final IconData icono;
  final String titulo;
  final String descripcion;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.botonVerde,
          child: Icon(icono, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textoTeal,
                ),
              ),
              const SizedBox(height: 2),
              Text(descripcion, style: _estiloCuerpo),
            ],
          ),
        ),
      ],
    );
  }
}