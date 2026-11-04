import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/chatbot_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/chatbot_model.dart';
import '../../models/message_chat_model.dart';
import '../../models/word_model.dart';

const _textoCuerpo = Color(0xFF2B3A3B);

class ChatbotView extends StatefulWidget {
  const ChatbotView({super.key});

  @override
  State<ChatbotView> createState() => _ChatbotViewState();
}

class _ChatbotViewState extends State<ChatbotView> {
  final _texto = TextEditingController();
  final _scroll = ScrollController();
  final _foco = FocusNode();
  int _ultimaCantidad = 0;

  @override
  void dispose() {
    _texto.dispose();
    _scroll.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _enviar(ChatbotController c) {
    if (_texto.text.trim().isEmpty) return;
    c.enviar(_texto.text);
    _texto.clear();
    _foco.requestFocus();
  }

  void _irAlFinal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ChatbotController>();
    final model = c.model;

    // Cuando llega un mensaje nuevo, baja hasta el final.
    if (c.mensajes.length != _ultimaCantidad) {
      _ultimaCantidad = c.mensajes.length;
      _irAlFinal();
    }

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
          child: Column(
            children: [
              _Encabezado(
                titulo: model.titulo,
                etiquetaVolver: model.etiquetaVolver,
                onVolver: () => c.volver(context),
              ),
              Expanded(
                child: Center(
                  // En pantallas anchas el chat no se estira de lado a lado.
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      children: [
                        Expanded(child: _Contenido(c: c, scroll: _scroll)),
                        if (c.mostrarSugerencias)
                          _Sugerencias(
                            etiqueta: model.etiquetaSugerencias,
                            palabras: model.sugerencias,
                            onTap: c.usarSugerencia,
                          ),
                        _BarraEntrada(
                          controller: _texto,
                          foco: _foco,
                          pista: model.pista,
                          etiquetaEnviar: model.etiquetaEnviar,
                          habilitado: c.puedeEscribir,
                          onEnviar: () => _enviar(c),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({
    required this.titulo,
    required this.etiquetaVolver,
    required this.onVolver,
  });

  final String titulo;
  final String etiquetaVolver;
  final VoidCallback onVolver;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: onVolver,
            tooltip: etiquetaVolver,
            iconSize: 28,
            color: AppColors.textoTeal,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.translate_rounded, color: AppColors.textoTeal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              titulo,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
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

/// Decide qué mostrar en el área central: carga, error o conversación.
class _Contenido extends StatelessWidget {
  const _Contenido({required this.c, required this.scroll});

  final ChatbotController c;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final model = c.model;

    if (c.cargando) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.botonVerde),
            const SizedBox(height: 12),
            Text(
              model.cargando,
              style: const TextStyle(color: AppColors.textoTeal, fontSize: 15),
            ),
          ],
        ),
      );
    }

    if (c.errorCarga) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40, color: Colors.redAccent),
            const SizedBox(height: 8),
            Text(model.errorCarga, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: c.cargar,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.botonVerde,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              child: Text(model.reintentar),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) => ListView.builder(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        itemCount: c.mensajes.length,
        itemBuilder: (_, i) => _Burbuja(
          mensaje: c.mensajes[i],
          model: model,
          anchoMax: box.maxWidth * 0.86,
        ),
      ),
    );
  }
}

class _Burbuja extends StatelessWidget {
  const _Burbuja({
    required this.mensaje,
    required this.model,
    required this.anchoMax,
  });

  final MensajeChat mensaje;
  final ChatbotModel model;
  final double anchoMax;

  @override
  Widget build(BuildContext context) {
    final esUsuario = mensaje.esUsuario;
    final r = mensaje.resultado;

    return Align(
      alignment: esUsuario ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        constraints: BoxConstraints(maxWidth: anchoMax),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: esUsuario ? AppColors.botonVerde : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(esUsuario ? 16 : 4),
            bottomRight: Radius.circular(esUsuario ? 4 : 16),
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mensaje.texto,
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                color: esUsuario ? Colors.white : _textoCuerpo,
              ),
            ),
            if (r != null) ...[
              for (final p in r.exactas)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _TarjetaDestacada(palabra: p),
                ),
              if (r.relacionadas.isNotEmpty)
                ..._lista(model.etiquetaRelacionadas, r.relacionadas),
              if (r.parecidas.isNotEmpty)
                ..._lista(model.etiquetaParecidas, r.parecidas),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _lista(String etiqueta, List<Word> palabras) => [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 2),
          child: Text(
            etiqueta,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textoTeal,
            ),
          ),
        ),
        for (final p in palabras) _FilaPalabra(palabra: p),
      ];
}

/// Traducción principal: la palabra en Kwe'sx Yuwe en grande.
/// Es seleccionable para poder copiar letras como ç, ũ o ẽ.
class _TarjetaDestacada extends StatelessWidget {
  const _TarjetaDestacada({required this.palabra});
  final Word palabra;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F7E4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBFE3B4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            palabra.nasaYuwe,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.tituloMarron,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            palabra.definicionVisible,
            style: const TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: AppColors.textoTeal,
            ),
          ),
        ],
      ),
    );
  }
}

/// Resultado secundario, más compacto.
class _FilaPalabra extends StatelessWidget {
  const _FilaPalabra({required this.palabra});
  final Word palabra;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.only(left: 10, top: 2, bottom: 2),
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: AppColors.botonVerde, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            palabra.nasaYuwe,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.tituloMarron,
            ),
          ),
          Text(
            palabra.definicionVisible,
            style: const TextStyle(fontSize: 12.5, color: _textoCuerpo),
          ),
        ],
      ),
    );
  }
}

class _Sugerencias extends StatelessWidget {
  const _Sugerencias({
    required this.etiqueta,
    required this.palabras,
    required this.onTap,
  });

  final String etiqueta;
  final List<String> palabras;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                etiqueta,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textoTeal,
                ),
              ),
            ),
          ),
          for (final p in palabras)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: ActionChip(
                  label: Text(p),
                  backgroundColor: Colors.white,
                  onPressed: () => onTap(p),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BarraEntrada extends StatelessWidget {
  const _BarraEntrada({
    required this.controller,
    required this.foco,
    required this.pista,
    required this.etiquetaEnviar,
    required this.habilitado,
    required this.onEnviar,
  });

  final TextEditingController controller;
  final FocusNode foco;
  final String pista;
  final String etiquetaEnviar;
  final bool habilitado;
  final VoidCallback onEnviar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: foco,
              enabled: habilitado,
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => onEnviar(),
              decoration: InputDecoration(
                hintText: pista,
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: habilitado ? onEnviar : null,
            tooltip: etiquetaEnviar,
            icon: const Icon(Icons.send_rounded),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.botonVerde,
              foregroundColor: Colors.white,
              fixedSize: const Size(52, 52),
            ),
          ),
        ],
      ),
    );
  }
}