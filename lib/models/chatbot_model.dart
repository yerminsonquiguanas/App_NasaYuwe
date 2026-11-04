/// Modelo de la pantalla del traductor: solo los textos que muestra la vista.
/// Las plantillas usan {palabra} como marcador.
class ChatbotModel {
  const ChatbotModel({
    required this.titulo,
    required this.saludo,
    required this.pista,
    required this.cargando,
    required this.errorCarga,
    required this.reintentar,
    required this.faltaPalabra,
    required this.encontrada,
    required this.sinCoincidenciaExacta,
    required this.soloParecidas,
    required this.noEncontrada,
    required this.etiquetaRelacionadas,
    required this.etiquetaParecidas,
    required this.etiquetaSugerencias,
    required this.etiquetaEnviar,
    required this.etiquetaVolver,
    required this.sugerencias,
  });

  final String titulo;
  final String saludo;
  final String pista;
  final String cargando;
  final String errorCarga;
  final String reintentar;
  final String faltaPalabra;
  final String encontrada;
  final String sinCoincidenciaExacta;
  final String soloParecidas;
  final String noEncontrada;
  final String etiquetaRelacionadas;
  final String etiquetaParecidas;
  final String etiquetaSugerencias;
  final String etiquetaEnviar;
  final String etiquetaVolver;
  final List<String> sugerencias;

  String textoEncontrada(String p) => encontrada.replaceAll('{palabra}', p);
  String textoSinCoincidenciaExacta(String p) =>
      sinCoincidenciaExacta.replaceAll('{palabra}', p);
  String textoSoloParecidas(String p) =>
      soloParecidas.replaceAll('{palabra}', p);
  String textoNoEncontrada(String p) =>
      noEncontrada.replaceAll('{palabra}', p);

  static const predeterminado = ChatbotModel(
    titulo: 'Asistente de traducción',
    saludo: "¡Hola! Pregúntame cómo se dice una palabra en español y te la "
        "traduzco al Kwe'sx Yuwe. Por ejemplo: «¿Cómo se dice agua?»",
    pista: 'Escribe una palabra en español…',
    cargando: 'Preparando el diccionario…',
    errorCarga: 'No se pudo cargar el diccionario.',
    reintentar: 'Reintentar',
    faltaPalabra:
        '¿Qué palabra quieres traducir? Escribe, por ejemplo: «¿Cómo se dice casa?»',
    encontrada: "«{palabra}» se dice así en Kwe'sx Yuwe:",
    sinCoincidenciaExacta:
        '«{palabra}» no aparece sola, pero sí en estas expresiones:',
    soloParecidas: 'No encontré «{palabra}». ¿Quisiste decir alguna de estas?',
    noEncontrada:
        'No encontré «{palabra}» en el diccionario. Revisa la ortografía o prueba con un sinónimo.',
    etiquetaRelacionadas: 'También aparece en:',
    etiquetaParecidas: 'Palabras que empiezan igual:',
    etiquetaSugerencias: 'Prueba con:',
    etiquetaEnviar: 'Enviar',
    etiquetaVolver: 'Volver',
    sugerencias: ['agua', 'casa', 'madre', 'sol', 'perro'],
  );
}