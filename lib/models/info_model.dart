import 'package:flutter/material.dart';

/// Secciones que se pueden elegir en la pantalla de información.
enum InfoSeccion {
  funcion('¿Para qué sirve?', Icons.lightbulb_outline),
  voces('Voces', Icons.record_voice_over_outlined),
  version('Versión', Icons.info_outline);

  const InfoSeccion(this.etiqueta, this.icono);

  final String etiqueta;
  final IconData icono;
}

/// Una función de la aplicación (icono + título + descripción).
class InfoFuncion {
  const InfoFuncion({
    required this.icono,
    required this.titulo,
    required this.descripcion,
  });

  final IconData icono;
  final String titulo;
  final String descripcion;
}

/// Crédito de una persona que prestó su voz para los audios.
class CreditoVoz {
  const CreditoVoz({required this.nombre, required this.rol});

  final String nombre;
  final String rol;
}

/// Modelo de la pantalla de información: solo datos, sin lógica.
class InfoModel {
  const InfoModel({
    required this.titulo,
    required this.proposito,
    required this.lema,
    required this.funciones,
    required this.introVoces,
    required this.voces,
    required this.version,
    required this.nombreVersion,
    required this.novedades,
  });

  final String titulo;
  final String proposito;
  final String lema;
  final List<InfoFuncion> funciones;
  final String introVoces;
  final List<CreditoVoz> voces;
  final String version;
  final String nombreVersion;
  final List<String> novedades;

  static const predeterminado = InfoModel(
    titulo: 'Información',
    proposito:
        "PIYA es una aplicación para aprender el Kwe'sx Yuwe de forma "
        'divertida. Reúne vocabulario, sonidos, juegos y cuentos para que '
        'niñas, niños y toda persona interesada se acerquen a la lengua y '
        'a la cultura Nasa.',
    lema: '¡Abrazando nuestras raíces, fortaleciendo nuestra cultura!',
    funciones: [
      InfoFuncion(
        icono: Icons.grid_view_rounded,
        titulo: 'Actividades para aprender',
        descripcion:
            'Módulos (vocales, alfabeto, números, colores, animales, '
            'plantas, familia, salud, tiempos, productos, juegos y cuentos) '
            'con imágenes y audios.',
      ),
      InfoFuncion(
        icono: Icons.volume_up_rounded,
        titulo: 'Escucha la pronunciación',
        descripcion:
            'Las palabras se pueden oír en la voz de hablantes, para '
            'aprender cómo suena la lengua.',
      ),
      InfoFuncion(
        icono: Icons.translate_rounded,
        titulo: 'Asistente de traducción',
        descripcion:
            "Pregunta cómo se dice una palabra en español y el asistente te "
            "responde en Kwe'sx Yuwe, usando un diccionario con más de 3.700 "
            'palabras.',
      ),
      InfoFuncion(
        icono: Icons.wifi_off_rounded,
        titulo: 'Sin conexión',
        descripcion:
            'Todo el contenido está dentro de la aplicación, así que puedes '
            'usarla sin internet.',
      ),
    ],
    introVoces:
        'Las voces que escuchas en la aplicación pertenecen a personas que '
        'quisieron compartir su lengua. ¡Gracias por hacer posible este '
        'aprendizaje!',
    // Creditos
    voces: [
      CreditoVoz(nombre: 'Yerelin Selena Quiguanas Ulcue', rol:
       'Vocales, alfabeto, animales, plantas, productos, numeros y meses'),
      CreditoVoz(nombre: 'Marian Sofía Zapata Quiguanas', rol: 'vocales'),
      CreditoVoz(nombre: 'Yeisi Yuneidi Quiguanas Trochez', rol: 'Vocales'),
      CreditoVoz(nombre: 'Yerminson Quiguanas Trochez', rol: 
      'Saludos, cuentos, tiempos, familia...'),
    ],
    version: '1.0',
    nombreVersion: 'Primera versión',
    novedades: [
      'Módulos de aprendizaje con imágenes y audio.',
      "Asistente de traducción de español a Kwe'sx Yuwe.",
      'Diccionario con 3.712 palabras.',
      'Funciona sin conexión a internet.',
    ],
  );
}