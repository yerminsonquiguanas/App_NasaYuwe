/// Modelo de la pantalla Home.
/// Contiene los textos que muestra la vista (título y descripciones
/// de accesibilidad de cada botón).
class HomeModel {
  const HomeModel({
    required this.titulo,
    required this.etiquetaInfo,
    required this.etiquetaChatbot,
    required this.etiquetaActividades,
  });

  final String titulo;
  final String etiquetaInfo;
  final String etiquetaChatbot;
  final String etiquetaActividades;

  static const predeterminado = HomeModel(
    titulo: 'WEÇX YUWEKWE',
    etiquetaInfo: 'Información',
    etiquetaChatbot: 'Asistente de traducción',
    etiquetaActividades: 'Ir a las actividades',
  );
}