import 'package:flutter/services.dart' show rootBundle;

import '../core/utils/text_normalizer.dart';
import '../models/word_model.dart';

/// Carga el diccionario CSV una sola vez y permite buscar de
/// español a Kwe'sx Yuwe.
class DictionaryService {
  static const rutaCsv = 'assets/data/diccionario_nasa_yuwe_final.csv';

  static const maxExactas = 5;
  static const maxRelacionadas = 4;
  static const maxParecidas = 4;

  final List<_Entrada> _entradas = [];
  final Map<String, List<int>> _porSinonimo = {};
  bool _cargado = false;

  bool get cargado => _cargado;
  int get totalPalabras => _entradas.length;

  Future<void> cargar() async {
    if (_cargado) return;
    cargarDesdeTexto(await rootBundle.loadString(rutaCsv));
  }

  /// Separado de [cargar] para poder probarlo sin assets.
  /// Formato: UTF-8, separador ';', primera línea = encabezado.
  void cargarDesdeTexto(String texto) {
    _entradas.clear();
    _porSinonimo.clear();

    final lineas = texto.split(RegExp(r'\r?\n'));
    for (var i = 1; i < lineas.length; i++) {
      final linea = lineas[i];
      final sep = linea.indexOf(';');
      if (sep < 0) continue;

      final definicion = linea.substring(0, sep).trim();
      final palabra = linea.substring(sep + 1).trim();
      if (definicion.isEmpty || palabra.isEmpty) continue;

      _agregar(Word(definicion: definicion, nasaYuwe: palabra));
    }
    _cargado = true;
  }

  void _agregar(Word w) {
    final indice = _entradas.length;
    final limpia = _sinParentesis(w.definicion);
    final normalizada = TextNormalizer.normalizar(limpia);

    _entradas.add(_Entrada(
      word: w,
      texto: normalizada,
      palabras: normalizada.split(' ').toSet(),
    ));

    // "trampa, catarro, resfriado, gripe." → 4 sinónimos que apuntan aquí.
    final sinonimos = limpia
        .split(RegExp(r'[,;.]'))
        .map((s) => TextNormalizer.sinArticulo(TextNormalizer.normalizar(s)))
        .where((s) => s.isNotEmpty)
        .toSet();

    for (final s in sinonimos) {
      _porSinonimo.putIfAbsent(s, () => []).add(indice);
    }
  }

  static String _sinParentesis(String t) =>
      t.replaceAll(RegExp(r'\([^)]*\)'), ' ');

  ResultadoBusqueda buscar(String termino) {
    final consulta =
        TextNormalizer.sinArticulo(TextNormalizer.normalizar(termino));
    if (consulta.isEmpty) return ResultadoBusqueda.vacio;

    final exactas = List<int>.from(_porSinonimo[consulta] ?? const <int>[]);
    final enExactas = exactas.toSet();
    final palabras = consulta.split(' ');
    final esUnaPalabra = palabras.length == 1;

    final relacionadas = <int>[];
    final parecidas = <int>[];

    for (var i = 0; i < _entradas.length; i++) {
      if (enExactas.contains(i)) continue;
      final e = _entradas[i];
      if (palabras.every(e.palabras.contains)) {
        relacionadas.add(i);
      } else if (esUnaPalabra &&
          consulta.length >= 3 &&
          e.palabras.any((w) => w.startsWith(consulta))) {
        parecidas.add(i);
      }
    }

    // Las definiciones más cortas son las más directas ("dolor." antes
    // que "Enfermarse, sufrir dolor.").
    int porLongitud(int a, int b) =>
        _entradas[a].texto.length.compareTo(_entradas[b].texto.length);
    exactas.sort(porLongitud);
    relacionadas.sort(porLongitud);
    parecidas.sort(porLongitud);

    List<Word> tomar(List<int> idx, int max) =>
        idx.take(max).map((i) => _entradas[i].word).toList();

    return ResultadoBusqueda(
      exactas: tomar(exactas, maxExactas),
      relacionadas: tomar(relacionadas, maxRelacionadas),
      // Las "parecidas" solo sirven cuando no hay nada mejor.
      parecidas: (exactas.isEmpty && relacionadas.isEmpty)
          ? tomar(parecidas, maxParecidas)
          : const [],
    );
  }
}

class _Entrada {
  const _Entrada({
    required this.word,
    required this.texto,
    required this.palabras,
  });

  final Word word;
  final String texto; // definición normalizada
  final Set<String> palabras; // palabras sueltas de la definición
}