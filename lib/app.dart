import 'package:app_nasa_yuwe/controllers/chatbot_controller.dart';
import 'package:app_nasa_yuwe/controllers/info_controller.dart';
import 'package:app_nasa_yuwe/models/activity_model.dart';
import 'package:app_nasa_yuwe/views/activities/activities_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/activities_controller.dart';
import 'core/constants/app_routes.dart';
import 'views/home/home_view.dart';
import 'views/start/start_view.dart';
import 'views/info/info_view.dart';
import 'views/chatbot/chatbot_view.dart';
import 'services/dictionary_service.dart';
import 'core/navigation/app_route_observer.dart';
import 'controllers/vocals_controller.dart';
import 'models/vocals_model.dart';
import 'views/modules/vocals/vocals_view.dart';
import 'views/modules/vocals/vowel_lesson_view.dart';
import 'models/vowel_lesson_model.dart';
import 'controllers/vowel_lesson_controller.dart';
import 'controllers/alphabet_controller.dart';
import 'views/alphabet/alphabet_view.dart';


class PiyaApp extends StatelessWidget {
  const PiyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PIYA',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
      initialRoute: AppRoutes.inicio,
      routes: {
        AppRoutes.inicio: (_) => const StartView(),
        AppRoutes.home: (_) => const HomeView(),

        // Marcadores temporales hasta construir cada pantalla.
        AppRoutes.info: (_) => ChangeNotifierProvider(
          create: (_) => InfoController(),
          child: const InfoView(),
        ),

        AppRoutes.chatbot: (context) => ChangeNotifierProvider(
          create: (_) => ChatbotController(
            diccionario: context.read<DictionaryService>(),
            )..cargar(),
            child: const ChatbotView(),
        ),

        AppRoutes.actividades: (_) => ChangeNotifierProvider(
          create: (_) => ActivitiesController(),
          child: const ActivitiesView(),
        ),

        AppRoutes.vocales: (_) => ChangeNotifierProvider(
          create: (_) => VocalsController(),
          child: const VocalesView(),
        ),

        // Marcador temporal: aquí irá el detalle de cada tipo de vocal.
        AppRoutes.vocalesDetalle: (context) {
          final category = 
          ModalRoute.of(context)?.settings.arguments as CategoryVocal?;
          final lesson = VowelLessonModel.forCategory(category?.id ?? '');

          if (lesson == null) return _Pendiente(category?.nombre ?? 'Vocales');
          return ChangeNotifierProvider(
            create: (_) => VowelLessonController(model: lesson),
            child: const VowelLessonView(),
          );
        },

        AppRoutes.alfabeto: (_) => ChangeNotifierProvider(
          create: (_) => AlphabetController(),
          child: const AlphabetView(),
        ),

        AppRoutes.module: (context) {
          final actividad = 
          ModalRoute.of(context)?.settings.arguments as Activity?;
          return _Pendiente(actividad?.nombre ?? 'Módulo');
        },
      },
    );
  }
}

class _Pendiente extends StatelessWidget {
  const _Pendiente(this.titulo);
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Center(child: Text('$titulo (pendiente)')),
    );
  }
}