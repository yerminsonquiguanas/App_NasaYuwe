import 'package:app_nasa_yuwe/services/dictionary_service.dart';
import 'package:app_nasa_yuwe/services/translator_service.dart';
import 'package:flutter_test/flutter_test.dart';

const _csv = 'Definición;Palabra\r\n'
    'perro.;Alku\r\n'
    'el perro cachorro.;Kisxkwe\r\n'
    'trampa, catarro, resfriado, gripe.;akh\r\n'
    'dolor.;aka\r\n'
    'el dolor;akasa\r\n'
    "Causar dolor.;kaaka'ja\r\n";

void main() {
  group('extraerTermino', () {
    test('quita la pregunta y el idioma', () {
      expect(
        TranslatorService.extraerTermino('¿Cómo se dice perro en Nasa Yuwe?'),
        'perro',
      );
      expect(
        TranslatorService.extraerTermino("como se dice la casa en kwe'sx yuwe"),
        'la casa',
      );
    });

    test('acepta una palabra suelta', () {
      expect(TranslatorService.extraerTermino('perro'), 'perro');
    });

    test('devuelve null si no hay palabra', () {
      expect(TranslatorService.extraerTermino('como se dice'), isNull);
    });
  });

  group('DiccionarioService.buscar', () {
    late DictionaryService s;
    setUp(() => s = DictionaryService()..cargarDesdeTexto(_csv));

    test('carga las entradas y encuentra por sinónimo', () {
      expect(s.totalPalabras, 6);
      expect(s.buscar('gripe').exactas.single.nasaYuwe, 'akh');
    });

    test('ordena primero la definición más directa', () {
      final r = s.buscar('dolor');
      expect(r.exactas.map((p) => p.nasaYuwe), ['aka', 'akasa']);
      expect(r.relacionadas.single.nasaYuwe, "kaaka'ja");
    });

    test('ignora mayúsculas y artículos', () {
      expect(s.buscar('El Perro').exactas.single.nasaYuwe, 'Alku');
    });

    test('sugiere palabras parecidas solo si no hay nada mejor', () {
      expect(s.buscar('perr').parecidas, isNotEmpty);
      expect(s.buscar('perro').parecidas, isEmpty);
    });

    test('devuelve vacío cuando no existe', () {
      expect(s.buscar('xyz').estaVacio, isTrue);
    });
  });
}