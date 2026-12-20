import 'package:flutter_tts/flutter_tts.dart';

/// Offline-first Android Neural TTS pronunciation service (US/UK + 0.75x/1.0x).
/// Online human audio caching and optional Piper ONNX voices plug in cleanly here.
class AudioService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized) return;
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    _initialized = true;
  }

  Future<void> speak(
    String text, {
    required String accent,
    bool slow = false,
  }) async {
    await _ensureInit();
    await _tts.stop();
    await _tts.setLanguage(accent); // 'en-US' or 'en-GB'
    await _tts.setSpeechRate(slow ? 0.36 : 0.48);
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
