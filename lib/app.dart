import 'package:app_nasa_yuwe/controllers/chatbot_controller.dart';
import 'package:app_nasa_yuwe/controllers/info_controller.dart';
import 'package:app_nasa_yuwe/controllers/months_controller.dart';
import 'package:app_nasa_yuwe/controllers/stories_controller.dart';
import 'package:app_nasa_yuwe/controllers/times_controller.dart';
import 'package:app_nasa_yuwe/models/activity_model.dart';
import 'package:app_nasa_yuwe/views/activities/activities_view.dart';
import 'package:app_nasa_yuwe/views/modules/animals/animals_view.dart';
import 'package:app_nasa_yuwe/views/modules/drawing/drawing_view.dart';
import 'package:app_nasa_yuwe/views/modules/months/months_view.dart';
import 'package:app_nasa_yuwe/views/modules/stories/stories_view.dart';
import 'package:app_nasa_yuwe/views/modules/times/times_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// La app principal: define las rutas y crea los controladores de cada pantalla.
import 'controllers/activities_controller.dart';
import 'controllers/animales_game_controller.dart';
import 'controllers/drawing_controller.dart';
import 'controllers/games_controller.dart';
import 'controllers/match_game_controller.dart';
import 'controllers/true_false_controller.dart';
import 'controllers/utensils_controller.dart';
import 'controllers/word_search_controller.dart';
import 'core/constants/app_routes.dart';
import 'views/home/home_view.dart';
import 'views/modules/games/animals_game_view.dart';
import 'views/modules/games/games_view.dart';
import 'views/modules/games/match_game_view.dart';
import 'views/modules/games/true_false_view.dart';
import 'views/modules/games/word_search_view.dart';
import 'views/modules/utensils/utensils_view.dart';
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
import 'views/modules/alphabet/alphabet_view.dart';
import 'controllers/numbers_controller.dart';
import 'views/modules/number/number_view.dart';
import 'controllers/colors_controller.dart';
import 'views/modules/color/colors_view.dart';
import 'controllers/family_controller.dart';
import 'views/modules/family/family_view.dart';
import 'controllers/animals_controller.dart';
import 'controllers/plants_controller.dart';
import 'views/modules/plants/plants_view.dart';
import 'controllers/products_controller.dart';
import 'views/modules/products/products_view.dart';
import 'controllers/phases_controller.dart';
import 'views/modules/phases/phases_view.dart';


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
        // Rutas de la app: cada ruta crea su controlador y lo pasa a la vista.
        AppRoutes.inicio: (_) => const StartView(),// La primera pantalla de la app, con el botón INICIAR.
        AppRoutes.home: (_) => const HomeView(), // La pantalla principal, con los botones de los módulos.

        // Marcadores temporales hasta construir cada pantalla.
        AppRoutes.info: (_) => ChangeNotifierProvider( // La pantalla de información, con el texto de la app.
          create: (_) => InfoController(),
          child: const InfoView(),
        ),

        AppRoutes.chatbot: (context) => ChangeNotifierProvider( // La pantalla del chatbot, con el controlador que maneja la conversación.
          create: (_) => ChatbotController(
            diccionario: context.read<DictionaryService>(),
            )..cargar(),
            child: const ChatbotView(),
        ),

        AppRoutes.actividades: (_) => ChangeNotifierProvider( // La pantalla de actividades, con el controlador que maneja la lista de actividades.
          create: (_) => ActivitiesController(),
          child: const ActivitiesView(),
        ),

        AppRoutes.vocales: (_) => ChangeNotifierProvider( // La pantalla de vocales, con el controlador que maneja la lista de vocales.
          create: (_) => VocalsController(),
          child: const VocalesView(),
        ),

        // Marcador temporal: aquí irá el detalle de cada tipo de vocal.
        AppRoutes.vocalesDetalle: (context) {
          final category = 
          ModalRoute.of(context)?.settings.arguments as CategoryVocal?;
          final lesson = VowelLessonModel.forCategory(category?.id ?? '');

          if (lesson == null) return _Pendiente(category?.nombre ?? 'Vocales'); // Si no hay lección para la categoría, muestra un marcador temporal.
          return ChangeNotifierProvider(
            create: (_) => VowelLessonController(model: lesson),
            child: const VowelLessonView(),
          );
        },

        AppRoutes.alfabeto: (_) => ChangeNotifierProvider(// La pantalla del alfabeto, con el controlador que maneja la lista de letras.
          create: (_) => AlphabetController(),
          child: const AlphabetView(),
        ),

        AppRoutes.numeros: (_) => ChangeNotifierProvider( // La pantalla de números, con el controlador que maneja la lista de números.
          create: (_) => NumbersController(),
          child: const NumbersView(),
        ),

        AppRoutes.colores: (_) => ChangeNotifierProvider(// La pantalla de colores, con el controlador que maneja la lista de colores.
          create: (_) => ColorsController(),
          child: const ColorsView(),
        ),

        AppRoutes.familia: (_) => ChangeNotifierProvider( // La pantalla de la familia, con el controlador que maneja la lista de miembros de la familia.
          create: (_) => FamilyController(),
          child: const FamilyView(),
        ),

        AppRoutes.animales: (_) => ChangeNotifierProvider( // La pantalla de animales, con el controlador que maneja la lista de animales.
          create: (_) => AnimalsController(), // Marcador temporal: aún no hay controlador para esta pantalla.
          child: const AnimalsView(),
        ),

        AppRoutes.plantas: (_) => ChangeNotifierProvider( // La pantalla de plantas, con el controlador que maneja la lista de plantas.
          create: (_) => PlantsController(),
          child: const PlantsView(),
        ),

        AppRoutes.productos: (_) => ChangeNotifierProvider( // La pantalla de productos, con el controlador que maneja la lista de productos.
          create: (_) => ProductsController(),
          child: const ProductsView(),
        ),

        AppRoutes.utensilios: (_) => ChangeNotifierProvider( // La pantalla de utensilios, con el controlador que maneja la lista de utensilios.
          create: (_) => UtensilsController(),
          child: const UtensilsView(),
        ),

        AppRoutes.fases: (_) => ChangeNotifierProvider( // La pantalla de fases lunares
          create: (_) => MoonPhasesController(),
          child: const MoonPhasesView(),
          ),

          AppRoutes.meses: (_) => ChangeNotifierProvider( // La pantalla de los meses
            create: (_) => MonthsController(),
            child: const MonthsView(),
            ),

          AppRoutes.tiempos: (_) => ChangeNotifierProvider( // Pantalla de los tiempos
            create: (_) => TimesController(),
            child: const TimesView(),
            ),

          AppRoutes.cuentos: (_) => ChangeNotifierProvider( // Pantalla de los cuentos
            create: (_) => StoriesController(),
            child: const StoriesView(),
            ),

            AppRoutes.juegos: (_) => ChangeNotifierProvider(// Pantalla de juegos
              create: (_) => GamesController(),
              child: const GamesView(),
            ),
        AppRoutes.juegoSopa: (_) => ChangeNotifierProvider( // Pantalla sopa de letra
              create: (_) => WordSearchController(),
              child: const WordSearchView(),
            ),
        AppRoutes.juegoAnimales: (_) => ChangeNotifierProvider( // pantalla juego animales
              create: (_) => AnimalsGameController(),
              child: const AnimalsGameView(),
            ),
        AppRoutes.juegoRelaciona: (_) => ChangeNotifierProvider( // Pantalla juego relaciona palabras
              create: (_) => MatchGameController(),
              child: const MatchGameView(),
            ),
        AppRoutes.juegoVF: (_) => ChangeNotifierProvider( // Pantalla juego verdadero falso
              create: (_) => TrueFalseController(),
              child: const TrueFalseView(),
            ),

        AppRoutes.dibujos: (_) => ChangeNotifierProvider(
          create: (_) => DrawingController(),
          child: const DrawingView(),
          ),

        AppRoutes.module: (context) { // Marcador temporal: aquí irá la pantalla de cada módulo.
          final actividad = 
          ModalRoute.of(context)?.settings.arguments as Activity?;
          return _Pendiente(actividad?.nombre ?? 'Módulo');
        },
      
      },
    );
  }
}

class _Pendiente extends StatelessWidget {// Marcador temporal: pantalla que indica que la funcionalidad aún no está implementada.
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