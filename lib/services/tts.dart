import 'package:flutter_tts/flutter_tts.dart';

/// Shared text-to-speech engine used for the app's voice guidance.
///
/// Replaces the discontinued `flutter_text_to_speech` plugin.
class Tts {
  Tts._();

  static final FlutterTts _tts = FlutterTts();

  static Future<void> speak(String text) async {
    try {
      await _tts.speak(text);
    } catch (e) {
      await _tts.stop();
    }
  }

  static Future<void> stop() => _tts.stop();
}
