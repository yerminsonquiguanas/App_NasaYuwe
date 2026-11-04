/// Interpreta la pregunta del usuario y extrae la palabra a traducir.
///   "¿Cómo se dice perro en Nasa Yuwe?"  →  "perro"
///   "traduce gato al kwe'sx yuwe"         →  "gato"
///   "perro"                               →  "perro"
class TranslatorService {
  TranslatorService._();

  static final _signos = RegExp(r'[¿?¡!.,:;"“”]');
  static final _espacios = RegExp(r'\s+');

  // "cómo se dice", "qué significa", "traduce"... (con o sin tilde).
  static final _prefijo = RegExp(
    r'^(?:(?:hola|oye|dime|por favor|quiero saber|quisiera saber)\s+)*'
    r'(?:c[oó]mo\s+(?:se\s+)?(?:dice|escribe|llama|pronuncia|traduce)'
    r'|qu[eé]\s+significa'
    r'|traducci[oó]n\s+de'
    r'|traduc(?:eme|ime|ir|e))'
    r'\s*(?:(?:la|una)\s+palabra\s+|(?:el\s+)?t[eé]rmino\s+)?'
    r'(?:de\s+|para\s+)?',
    caseSensitive: false,
  );

  // "en nasa yuwe", "al kwe'sx yuwe", "en la lengua nasa yuwe"...
  static final _sufijo = RegExp(
    r"(?<=^|\s)(?:(?:en|al|a|del|de|para)\s+)?"
    r"(?:(?:la\s+)?lengua\s+|(?:el\s+)?idioma\s+)?"
    r"(?:nasa\s?yuwe|kwe['’]?\s?sx\s?yuwe|nasa|kwe['’]?\s?sx|yuwe)$",
    caseSensitive: false,
  );

  /// Devuelve la palabra tal como la escribió el usuario (con sus tildes),
  /// o null si la pregunta no contiene ninguna palabra.
  static String? extraerTermino(String pregunta) {
    var t = pregunta.replaceAll(_signos, ' ').replaceAll(_espacios, ' ').trim();
    t = t.replaceFirst(_prefijo, '');
    t = t.replaceFirst(_sufijo, '').trim();
    return t.isEmpty ? null : t;
  }
}