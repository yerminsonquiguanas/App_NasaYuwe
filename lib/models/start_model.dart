
/// Modelo de la pantalla de bienvenida EWA.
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

  static const predeterminado = StartModel(
    titulo: "KWE'SX YUWE PIYAKA",
    subtitulo: "¡Aprendamos Kwe'sx Yuwe juntos!",
    lema: "Jugando, explorando y aprendiendo,\n"
        "fortalecemos nuestra lengua y cultura.",
    textoBoton: "¡VAMOS A APRENDER!",
  );
}
