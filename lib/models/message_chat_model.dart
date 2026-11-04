import 'word_model.dart';

/// Un mensaje de la conversación (del usuario o del asistente).
class MensajeChat {
  const MensajeChat({
    required this.texto,
    required this.esUsuario,
    this.resultado,
  });

  factory MensajeChat.usuario(String texto) =>
      MensajeChat(texto: texto, esUsuario: true);

  factory MensajeChat.bot(String texto, {ResultadoBusqueda? resultado}) =>
      MensajeChat(texto: texto, esUsuario: false, resultado: resultado);

  final String texto;
  final bool esUsuario;

  /// Traducciones encontradas (solo en mensajes del asistente).
  final ResultadoBusqueda? resultado;
}