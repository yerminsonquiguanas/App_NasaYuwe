import 'dart:collection';

import 'package:flutter/material.dart';

import '../models/chatbot_model.dart';
import '../models/message_chat_model.dart';
import '../services/dictionary_service.dart';
import '../services/translator_service.dart';

/// Controlador del traductor: carga el diccionario, mantiene la
/// conversación y decide qué responder a cada pregunta.
class ChatbotController extends ChangeNotifier {
  ChatbotController({
    required DictionaryService diccionario,
    ChatbotModel model = ChatbotModel.predeterminado,
  })  : _diccionario = diccionario,
        _model = model;

  final DictionaryService _diccionario;
  final ChatbotModel _model;
  final List<MensajeChat> _mensajes = [];

  bool _cargando = true;
  bool _errorCarga = false;
  bool _disposed = false;

  ChatbotModel get model => _model;
  UnmodifiableListView<MensajeChat> get mensajes =>
      UnmodifiableListView(_mensajes);
  bool get cargando => _cargando;
  bool get errorCarga => _errorCarga;
  bool get puedeEscribir => !_cargando && !_errorCarga;

  /// Las sugerencias se muestran solo al comenzar la conversación.
  bool get mostrarSugerencias => puedeEscribir && _mensajes.length <= 1;

  /// Carga el diccionario y muestra el saludo. También sirve para reintentar.
  Future<void> cargar() async {
    _cargando = true;
    _errorCarga = false;
    _notificar();

    try {
      await _diccionario.cargar();
      if (_mensajes.isEmpty) _mensajes.add(MensajeChat.bot(_model.saludo));
    } catch (_) {
      _errorCarga = true;
    } finally {
      _cargando = false;
      _notificar();
    }
  }

  void enviar(String texto) {
    final pregunta = texto.trim();
    if (pregunta.isEmpty || !puedeEscribir) return;

    _mensajes.add(MensajeChat.usuario(pregunta));
    _mensajes.add(_responder(pregunta));
    _notificar();
  }

  void usarSugerencia(String palabra) =>
      enviar("¿Cómo se dice $palabra en Kwe'sx Yuwe?");

  MensajeChat _responder(String pregunta) {
    final termino = TranslatorService.extraerTermino(pregunta);
    if (termino == null) return MensajeChat.bot(_model.faltaPalabra);

    final r = _diccionario.buscar(termino);
    if (r.estaVacio) {
      return MensajeChat.bot(_model.textoNoEncontrada(termino));
    }

    final intro = r.exactas.isNotEmpty
        ? _model.textoEncontrada(termino)
        : r.relacionadas.isNotEmpty
            ? _model.textoSinCoincidenciaExacta(termino)
            : _model.textoSoloParecidas(termino);

    return MensajeChat.bot(intro, resultado: r);
  }

  void volver(BuildContext context) => Navigator.of(context).pop();

  // La carga es asíncrona: si el usuario sale antes de que termine,
  // evitamos notificar a un controlador ya liberado.
  void _notificar() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}