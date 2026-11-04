/// Utilidades para comparar textos en español sin que importen
/// mayúsculas, tildes o puntuación. Solo se usa para BUSCAR; lo que se
/// muestra al usuario siempre es el texto original.
class TextNormalizer {
  TextNormalizer._();

  static const _acentos = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
  };

  static final _noPermitidos = RegExp(r'[^a-zñ0-9\s]');
  static final _espacios = RegExp(r'\s+');
  static final _articulo = RegExp(r'^(el|la|los|las|un|una|unos|unas)\s+');

  /// Minúsculas, sin tildes, sin puntuación y con espacios simples.
  /// La ñ se conserva porque cambia el significado (año ≠ ano).
  static String normalizar(String texto) {
    final sb = StringBuffer();
    for (final rune in texto.toLowerCase().runes) {
      final c = String.fromCharCode(rune);
      sb.write(_acentos[c] ?? c);
    }
    return sb
        .toString()
        .replaceAll(_noPermitidos, ' ')
        .replaceAll(_espacios, ' ')
        .trim();
  }

  /// Quita el artículo inicial de un texto ya normalizado ("la casa" → "casa").
  static String sinArticulo(String normalizado) {
    final r = normalizado.replaceFirst(_articulo, '');
    return r.isEmpty ? normalizado : r;
  }
}