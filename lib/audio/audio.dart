import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../state/app_state.dart';

/// Interfeys ovozlari (musiqasiz, yumshoq) va qiroat.
class Sfx {
  static const open = 'assets/sounds/soz-ochilishi.wav';
  static const ayahEnd = 'assets/sounds/oyat-yakuni.wav';
  static const done = 'assets/sounds/yutuq.wav';
  static const ping = 'assets/sounds/eslatma.wav';
}

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _ui = AudioPlayer();
  final AudioPlayer recitation = AudioPlayer();

  /// Hozir o'qilayotgan oyat (sura, oyat) yoki null.
  final ValueNotifier<(int, int)?> nowPlaying = ValueNotifier(null);

  Future<void> sfx(String asset, {required bool enabled}) async {
    if (!enabled) return;
    try {
      await _ui.setAsset(asset);
      await _ui.setVolume(.6);
      await _ui.play();
    } catch (e) {
      debugPrint('sfx: $e');
    }
  }

  static String ayahUrl(Reciter r, int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/${r.folder}/$s$a.mp3';
  }

  /// Oyatni ijro etadi. Tugagach [onDone] chaqiriladi (keyingi oyatga o'tish uchun).
  Future<void> playAyah(Reciter r, int surah, int ayah, {VoidCallback? onDone}) async {
    try {
      nowPlaying.value = (surah, ayah);
      await recitation.setUrl(ayahUrl(r, surah, ayah));
      final sub = recitation.playerStateStream.listen(null);
      sub.onData((st) {
        if (st.processingState == ProcessingState.completed) {
          sub.cancel();
          if (nowPlaying.value == (surah, ayah)) {
            nowPlaying.value = null;
            onDone?.call();
          }
        }
      });
      await recitation.play();
    } catch (e) {
      debugPrint('qiroat: $e');
      nowPlaying.value = null;
    }
  }

  Future<void> stop() async {
    nowPlaying.value = null;
    await recitation.stop();
  }
}
