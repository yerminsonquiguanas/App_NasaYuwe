import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'controllers/home_controller.dart';
import 'controllers/start_controller.dart';
import 'services/audio_service.dart';
import 'services/dictionary_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // El prototipo original es horizontal.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(
    MultiProvider(
      providers: [
        // Servicios compartidos por toda la app.
        Provider<DictionaryService>(create: (_) => DictionaryService()),
        Provider<AudioService>(
          create: (_) => AudioService(),
          dispose: (_, audio) => audio.dispose(),
        ),
        ChangeNotifierProvider(create: (_) => StartController()),
        ChangeNotifierProvider(
          create: (context) =>
              HomeController(audio: context.read<AudioService>()),
        ),
        // InfoController y ChatbotController se crean en sus rutas (app.dart).
      ],
      child: const PiyaApp(),
    ),
  );
}