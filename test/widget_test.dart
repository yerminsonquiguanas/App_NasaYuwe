import 'package:app_nasa_yuwe/app.dart';
import 'package:app_nasa_yuwe/controllers/home_controller.dart';
import 'package:app_nasa_yuwe/controllers/start_controller.dart';
import 'package:app_nasa_yuwe/services/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _AudioFalso extends AudioService {
  int reproducciones = 0;
  int detenciones = 0;

  @override
  Future<void> reproducir(String ruta) async => reproducciones++;

  @override
  Future<void> detener() async => detenciones++;
}

void main() {
  testWidgets('Home suena una vez por entrada y el play abre actividades',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final audio = _AudioFalso();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AudioService>.value(value: audio),
          ChangeNotifierProvider(create: (_) => StartController()),
          ChangeNotifierProvider(
            create: (c) => HomeController(audio: c.read<AudioService>()),
          ),
        ],
        child: const PiyaApp(),
      ),
    );

    // Inicio → Home: el sonido se pide una sola vez.
    expect(find.text("KWE'SX YUWE PIYAKA"), findsOneWidget);
    await tester.tap(find.text('¡VAMOS A APRENDER!'));
    await tester.pumpAndSettle();
    expect(find.text('WEÇX YUWEKWE'), findsOneWidget);
    expect(audio.reproducciones, 1);

    // Home → Actividades: el sonido se corta.
    await tester.tap(find.byTooltip('Ir a las actividades'));
    await tester.pumpAndSettle();
    expect(find.text('Elige una actividad'), findsOneWidget);
    expect(audio.detenciones, greaterThanOrEqualTo(1));

    // Una actividad abre su módulo (marcador temporal) y se puede volver.
    await tester.tap(find.text('Animales'));
    await tester.pumpAndSettle();
    expect(find.text('Animales (pendiente)'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // La casita vuelve al Home y el sonido suena de nuevo.
    await tester.tap(find.byTooltip('Volver al inicio'));
    await tester.pumpAndSettle();
    expect(find.text('WEÇX YUWEKWE'), findsOneWidget);
    expect(audio.reproducciones, 2);

    // Vocales: se puede avanzar y retroceder entre ejemplos.
    await tester.tap(find.text('VOCALES SENCILLAS'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 8'), findsOneWidget);

    await tester.tap(find.text('SIGUIENTE'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 8'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
  });
}