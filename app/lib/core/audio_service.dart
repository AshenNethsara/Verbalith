import 'package:flutter_tts/flutter_tts.dart';

class AudioService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized) return;
    await _tts.setSpeechRate(0.46);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _initialized = true;
  }

  Future<void> speak(String text, {String accent = 'en-GB'}) async {
    if (text.trim().isEmpty) return;
    try {
      await _ensureInit();
      await _tts.stop();
      await _tts.setLanguage(accent);
      await _tts.speak(text);
    } catch (_) {
      // Fail silently on emulators without TTS engines.
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
