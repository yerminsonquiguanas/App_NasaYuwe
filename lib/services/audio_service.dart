import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Reproduce efectos de sonido cortos desde los assets.
/// El reproductor se crea al primer uso (lazy), así las pruebas pueden
/// sustituir este servicio sin tocar el plugin de audio.
class AudioService {
  AudioPlayer? _player;

  AudioPlayer get _p => _player ??= AudioPlayer();

  /// Reproduce el audio UNA vez (si ya sonaba, lo reinicia).
  /// [ruta] es la ruta completa del asset: 'assets/audio/archivo.mp3'.
  Future<void> reproducir(String ruta) async {
    try {
      await _p.stop();
      await _p.play(AssetSource(ruta.replaceFirst('assets/', '')));
    } catch (e) {
      // Un audio que falla (archivo ausente, navegador que bloquea
      // el autoplay) nunca debe tumbar la app.
      debugPrint('No se pudo reproducir $ruta: $e');
    }
  }

  Future<void> detener() async {
    final p = _player;
    if (p == null) return;
    try {
      await p.stop();
    } catch (_) {}
  }

  void dispose() => _player?.dispose();
}