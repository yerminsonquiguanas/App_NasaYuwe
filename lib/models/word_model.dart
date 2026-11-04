/// Una entrada del diccionario: definición en español → palabra en Kwe'sx Yuwe.
class Word {
  const Word({required this.definicion, required this.nasaYuwe});

  final String definicion;
  final String nasaYuwe;

  /// Definición lista para mostrar: sin punto final y con mayúscula inicial.
  String get definicionVisible {
    var t = definicion.trim();
    while (t.endsWith('.')) {
      t = t.substring(0, t.length - 1).trimRight();
    }
    if (t.isEmpty) return definicion;
    return t[0].toUpperCase() + t.substring(1);
  }
}

/// Resultado de una búsqueda, ordenado por relevancia.
class ResultadoBusqueda {
  const ResultadoBusqueda({
    this.exactas = const [],
    this.relacionadas = const [],
    this.parecidas = const [],
  });

  /// La palabra buscada coincide con la definición o uno de sus sinónimos.
  final List<Word> exactas;

  /// Frases que contienen la palabra buscada.
  final List<Word> relacionadas;

  /// Palabras que empiezan igual (solo si no hay nada mejor).
  final List<Word> parecidas;

  bool get estaVacio =>
      exactas.isEmpty && relacionadas.isEmpty && parecidas.isEmpty;

  static const vacio = ResultadoBusqueda();
}