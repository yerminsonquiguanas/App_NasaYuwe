/// Textos que comparten todas las pantallas del módulo
/// (encabezado y dialogo de salida del módulo)
class TextCommon {
  const TextCommon({
    required this.etiquetaVolver,
    required this.etiquetaInicio,
    required this.etiquetaCerrar,
    required this.tituloSalir,
    required this.mensajeSalir,
    required this.botonQuedarme,
    required this.botonSalir,
  });

  final String etiquetaVolver;
  final String etiquetaInicio;
  final String etiquetaCerrar;
  final String tituloSalir;
  final String mensajeSalir;
  final String botonQuedarme;
  final String botonSalir;

  static const predeterminado = TextCommon(
    etiquetaVolver: 'Volver',
    etiquetaInicio: 'Ir al inicio',
    etiquetaCerrar: 'Cerrar la aplicación',
    tituloSalir: '¿Quieres salir?',
    mensajeSalir: 'Puedes volver cuando quieras. ¡Te esperamos!',
    botonQuedarme: 'Seguir aprendiendo',
    botonSalir: 'Salir',
  );
}