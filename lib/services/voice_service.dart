import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  // Variables to track state
  bool isSpeaking = false;
  bool isListening = false;

  // Function to make the App Talk
  Future<void> speak(String text, Function(bool) onStatusChange) async {
    onStatusChange(true); // Tell UI we are speaking
    await _tts.speak(text);

    _tts.setCompletionHandler(() {
      onStatusChange(false); // Tell UI we stopped
    });
  }

  // Function to make the App Listen
  Future<void> listen(
    Function(String) onResult,
    Function(bool) onStatusChange,
  ) async {
    bool available = await _stt.initialize();
    if (available) {
      onStatusChange(true); // Turn on red "Listening" icon
      _stt.listen(
        onResult: (result) {
          onResult(result.recognizedWords);
          if (result.finalResult) {
            onStatusChange(false); // Turn off red icon
          }
        },
      );
    }
  }
}
