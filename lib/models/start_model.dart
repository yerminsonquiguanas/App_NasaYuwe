/// Modelo de la pantalla de inicio.
/// Contiene únicamente los datos (textos) que muestra la vista.
class StartModel {
  const StartModel({
    required this.titulo,
    required this.subtitulo,
    required this.lema,
    required this.textoBoton,
  });

  final String titulo;
  final String subtitulo;
  final String lema;
  final String textoBoton;

  /// Textos por defecto de la aplicación.
  static const predeterminado = StartModel(
    titulo: "KWE'SX YUWE PIYAKA",
    subtitulo: "Aprendamos el Kwe'sx Yuwe juntos",
    lema: "¡Jugando y aprendiendo,\nfortalecemos nuestra cultura!",
    textoBoton: '¡VAMOS A APRENDER!',
  );
}